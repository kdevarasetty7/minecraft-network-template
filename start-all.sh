#!/usr/bin/env bash
# Starts every server in its own tmux session (mc-login, mc-lobby, ..., mc-proxy).
# Usage: bash start-all.sh      Attach to one with: tmux attach -t mc-lobby   (detach: Ctrl+B then D)
cd "$(dirname "$0")"
command -v tmux >/dev/null || { echo "tmux is required (sudo apt install tmux). Or start each folder's start.sh by hand."; exit 1; }

start() {  # folder
  if tmux has-session -t "mc-$1" 2>/dev/null; then echo "mc-$1 is already running."; return; fi
  [ -f "$1/start.sh" ] || return
  tmux new-session -d -s "mc-$1" -c "$PWD/$1" "bash start.sh"
  echo "Started $1"
}

# Backends first (login, then lobby, then the rest), proxy last.
ORDER="login lobby"
for d in */; do d=${d%/}; ORDER="$ORDER $d"; done
for d in $(printf '%s\n' $ORDER | awk '!seen[$0]++'); do
  [ "$d" = proxy ] && continue
  [ -f "$d/server.properties" ] && start "$d"
done
echo "Waiting 20 seconds for the backends before starting the proxy..."
sleep 20
start proxy
echo "All started. List sessions: tmux ls"
