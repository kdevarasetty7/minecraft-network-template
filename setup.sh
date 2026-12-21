#!/usr/bin/env bash
# Builds the server folders from the flat files in this repo.
# Usage: bash setup.sh ["Your Server Name"]
# Safe to re-run: it never overwrites files that already exist.
set -e
cd "$(dirname "$0")"

# --- server name (shown in the MOTD) ---
NAME="$1"
if [ -z "$NAME" ] && [ -f network.conf ]; then . ./network.conf; NAME="$NETWORK_NAME"; fi
if [ -z "$NAME" ] && [ -t 0 ]; then read -r -p "Server name (shown in the MOTD) [MyServer]: " NAME; fi
NAME=${NAME:-MyServer}
NAME=$(printf '%s' "$NAME" | tr -d '/&\\|"$`')
printf 'NETWORK_NAME="%s"\n' "$NAME" > network.conf

# --- proxy ---
mkdir -p proxy
[ -f proxy/velocity.toml ] || sed "s|YourServer|$NAME|g" velocity.toml > proxy/velocity.toml
[ -f proxy/start.sh ] || cp start-proxy.sh proxy/start.sh

# Random forwarding secret shared by the proxy and every backend.
if [ ! -f proxy/forwarding.secret ]; then
  head -c 64 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 24 > proxy/forwarding.secret
fi
SECRET=$(cat proxy/forwarding.secret)

# --- backends ---
make_backend() {  # name memory
  mkdir -p "$1/config"
  [ -f "$1/server.properties" ] || sed "s|YourServer|$NAME|g" "$1-server.properties" > "$1/server.properties"
  [ -f "$1/start.sh" ] || sed "s/^MEM=.*/MEM=$2/" start-backend.sh > "$1/start.sh"
  [ -f "$1/config/paper-global.yml" ] || sed "s/CHANGE_ME_PASTE_FORWARDING_SECRET_HERE/$SECRET/" paper-global.example.yml > "$1/config/paper-global.yml"
}
make_backend login 1G
make_backend lobby 2G
make_backend survival 4G

chmod +x proxy/start.sh login/start.sh lobby/start.sh survival/start.sh 2>/dev/null || true

echo
echo "Done. Server name: $NAME"
echo "Folders created: proxy login lobby survival"
echo
echo "Next:"
echo "  1. bash download-jars.sh        (downloads Paper and Velocity)"
echo "  2. install plugins from plugins.md (AuthMe on login, EaglerXServer + Via* on proxy)"
echo "  3. accept the Minecraft EULA in each server's eula.txt (if you agree)"
echo "  4. bash doctor.sh               (checks your setup)"
echo "  5. bash start-all.sh            (needs tmux)"
echo "Keep proxy/forwarding.secret private. It is git-ignored."
