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

# Raycast does not always inherit the interactive shell's PATH.
export PATH="$HOME/.nix-profile/bin:/etc/profiles/per-user/$(/usr/bin/id -un)/bin:/run/current-system/sw/bin:/opt/homebrew/bin:$PATH"

if [[ ${1:-} == --run-in-ghostty ]]; then
  exec tmux new-session -A -s "$SESSION" /opt/homebrew/bin/rtg
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P) || exit 1
script_path="$script_dir/${BASH_SOURCE[0]##*/}"

# Match Ghostty terminals to tmux clients by TTY, not by tab title.
client_ttys=$(tmux list-clients -t "=$SESSION" -F '#{client_tty}' 2>/dev/null)

exec /usr/bin/osascript - "$script_path" "$client_ttys" <<'APPLESCRIPT'
on run argv
  set scriptPath to item 1 of argv
  set clientTTYs to item 2 of argv

  if clientTTYs is not "" then
    if application "Ghostty" is not running then return
    set attachedTTYs to paragraphs of clientTTYs
    tell application "Ghostty"
      repeat with termRef in terminals
        if attachedTTYs contains (tty of termRef) then
          activate
          focus termRef
          return
        end if
      end repeat
    end tell
    -- The session is attached in a different terminal app.
    return
  end if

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
