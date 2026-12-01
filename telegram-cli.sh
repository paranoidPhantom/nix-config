#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Telegram CLI
# @raycast.mode silent

# Optional parameters:
# @raycast.icon https://api.iconify.design/logos/telegram.svg
# @raycast.description Launch RTG

# Documentation:
# @raycast.author andrei_hudalla
# @raycast.authorURL https://raycast.com/andrei_hudalla

SESSION=rtg
# Keep RTG out of the default server's session list and bare `tmux a`.
SOCKET=rtg

# Raycast does not always inherit the interactive shell's PATH.
export PATH="$HOME/.nix-profile/bin:/etc/profiles/per-user/$(/usr/bin/id -un)/bin:/run/current-system/sw/bin:/opt/homebrew/bin:$PATH"

if [[ ${1:-} == --run-in-ghostty ]]; then
  exec tmux -L "$SOCKET" new-session -A -s "$SESSION" /opt/homebrew/bin/rtg
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P) || exit 1
script_path="$script_dir/${BASH_SOURCE[0]##*/}"

# tmux can briefly list a client after its Ghostty tab has closed. Only a
# matching Ghostty surface or a live client in another terminal blocks launch.
clients=$(tmux -L "$SOCKET" list-clients -t "=$SESSION" -F '#{client_tty} #{client_termname}' 2>/dev/null)
client_ttys=()
other_terminal=false
while read -r client_tty term_name; do
  [[ -n $client_tty ]] || continue
  client_ttys+=("$client_tty")
  if [[ $term_name != xterm-ghostty && -c $client_tty ]]; then
    other_terminal=true
  fi
done <<< "$clients"

exec /usr/bin/osascript - "$script_path" "$other_terminal" "${client_ttys[@]}" <<'APPLESCRIPT'
on run argv
  set scriptPath to item 1 of argv
  set otherTerminal to item 2 of argv

  if (count of argv) > 2 and application "Ghostty" is running then
    set attachedTTYs to items 3 thru -1 of argv
    tell application "Ghostty"
      repeat with termRef in terminals
        try
          if attachedTTYs contains (tty of termRef) then
            activate
            focus termRef
            return
          end if
        end try
      end repeat
    end tell
  end if
  if otherTerminal is "true" then return

  tell application "Ghostty"
    activate
    set cfg to new surface configuration
    set command of cfg to "/bin/bash " & quoted form of scriptPath & " --run-in-ghostty"
    set wait after command of cfg to true
    if (count of windows) is 0 then
      set win to new window with configuration cfg
      set rtgTab to selected tab of win
    else
      set rtgTab to new tab in front window with configuration cfg
    end if
    focus (focused terminal of rtgTab)
  end tell
end run
APPLESCRIPT
