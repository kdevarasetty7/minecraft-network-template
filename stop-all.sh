#!/usr/bin/env bash
# Stops everything started by start-all.sh (proxy first, then backends), saving worlds properly.
cd "$(dirname "$0")"
command -v tmux >/dev/null || { echo "tmux is required."; exit 1; }
if tmux has-session -t mc-proxy 2>/dev/null; then tmux send-keys -t mc-proxy "end" Enter; echo "Stopping proxy"; sleep 3; fi
for s in $(tmux ls -F '#S' 2>/dev/null | grep '^mc-' | grep -v '^mc-proxy$'); do
  tmux send-keys -t "$s" "stop" Enter
  echo "Stopping ${s#mc-}"
done
