#!/usr/bin/env bash
# Usage: bash new-server.sh <name> <port> [memory]
# Example: bash new-server.sh bedwars 25569 2G
set -e
cd "$(dirname "$0")"

NAME="$1"; PORT="$2"; MEM="${3:-2G}"
if [ -z "$NAME" ] || [ -z "$PORT" ]; then
  echo "Usage: bash new-server.sh <name> <port> [memory]"; exit 1
fi
if ! echo "$NAME" | grep -Eq '^[a-z0-9-]+$'; then
  echo "Name must be lowercase letters, numbers and dashes only."; exit 1
fi
if ! echo "$PORT" | grep -Eq '^[0-9]+$' || [ "$PORT" -lt 1024 ] || [ "$PORT" -gt 65535 ]; then
  echo "Port must be a number between 1024 and 65535."; exit 1
fi
if [ ! -f proxy/forwarding.secret ] || [ ! -f proxy/velocity.toml ]; then
  echo "Run 'bash setup.sh' first."; exit 1
fi
if [ -e "$NAME" ]; then
  echo "Folder '$NAME' already exists."; exit 1
fi
if grep -Eq "^[^#]*127\.0\.0\.1:$PORT\"" proxy/velocity.toml; then
  echo "Port $PORT is already used in proxy/velocity.toml."; exit 1
fi

SECRET=$(cat proxy/forwarding.secret)
# Server name for the MOTD: from network.conf (written by setup.sh), else from the template file.
if [ -f network.conf ]; then . ./network.conf; fi
PREFIX="${NETWORK_NAME:-$(grep '^motd=' template-server.properties | sed 's/^motd=//; s/ NewServer$//')}"

mkdir -p "$NAME/config"
sed "s|^server-port=.*|server-port=$PORT|; s|^motd=.*|motd=$PREFIX $NAME|" template-server.properties > "$NAME/server.properties"
sed "s/^MEM=.*/MEM=$MEM/" start-backend.sh > "$NAME/start.sh"
sed "s/CHANGE_ME_PASTE_FORWARDING_SECRET_HERE/$SECRET/" paper-global.example.yml > "$NAME/config/paper-global.yml"
chmod +x "$NAME/start.sh" 2>/dev/null || true

# Register in Velocity (inserted below the example lines).
if ! grep -Eq "^$NAME *=" proxy/velocity.toml; then
  sed -i "/^# skyblock/a $NAME = \"127.0.0.1:$PORT\"" proxy/velocity.toml
fi

echo "Created $NAME on port $PORT ($MEM) and added it to proxy/velocity.toml."
echo "Next: bash download-jars.sh (adds paper.jar), accept the EULA, add plugins, restart the proxy."
