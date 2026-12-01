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

# Do not open another terminal when RTG is already attached somewhere.
if command -v tmux >/dev/null 2>&1 \
  && tmux has-session -t "$SESSION" 2>/dev/null \
  && tmux list-clients -t "$SESSION" -F '#{client_tty}' 2>/dev/null | grep -q .; then
  exit 0
fi

if [[ ${1:-} == --run-in-ghostty ]]; then
  exec tmux new-session -A -s "$SESSION" /opt/homebrew/bin/rtg
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P) || exit 1
exec /usr/bin/open -na ghostty.app --args --wait-after-command=true \
  -e /bin/bash "$script_dir/${BASH_SOURCE[0]##*/}" --run-in-ghostty
