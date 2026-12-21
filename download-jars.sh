#!/usr/bin/env bash
# Downloads the latest Velocity and Paper jars from PaperMC's official download service.
# Usage: bash download-jars.sh [minecraft_version]     (default 26.3)
# Run setup.sh first. Existing jars are kept; delete a jar to re-download it.
set -e
cd "$(dirname "$0")"

MC="${1:-26.3}"
UA="minecraft-network-template/1.0 (https://github.com/kdevarasetty7/minecraft-network-template)"
API="https://fill.papermc.io/v3/projects"

command -v curl >/dev/null || { echo "curl is required."; exit 1; }
command -v python3 >/dev/null || { echo "python3 is required."; exit 1; }
[ -d proxy ] || { echo "Run 'bash setup.sh' first."; exit 1; }

# Prints: url sha256 channel   (prefers a STABLE build, otherwise the newest one)
pick_build() {  # project version
  curl -fsSL -H "User-Agent: $UA" "$API/$1/versions/$2/builds" | python3 -c '
import sys, json
b = json.load(sys.stdin)
if not isinstance(b, list) or not b:
    sys.exit(1)
pick = next((x for x in b if x.get("channel") == "STABLE"), b[0])
d = pick["downloads"]["server:default"]
print(d["url"], (d.get("checksums") or {}).get("sha256") or "-", pick.get("channel") or "?")
'
}

latest_velocity_version() {
  curl -fsSL -H "User-Agent: $UA" "$API/velocity" | python3 -c '
import sys, json
v = json.load(sys.stdin)["versions"]
first = next(iter(v))
print(v[first][0])
'
}

download() {  # project version destination
  local info url sha chan
  info=$(pick_build "$1" "$2") || { echo "No $1 $2 build found. Download it by hand: https://papermc.io/downloads/$1"; return 1; }
  read -r url sha chan <<< "$info"
  echo "Downloading $1 $2 ($chan build)..."
  curl -fL --progress-bar -H "User-Agent: $UA" -o "$3.part" "$url"
  if [ "$sha" != "-" ] && command -v sha256sum >/dev/null; then
    echo "$sha  $3.part" | sha256sum -c --quiet - || { echo "Checksum mismatch, download deleted."; rm -f "$3.part"; return 1; }
  fi
  mv "$3.part" "$3"
}

# Velocity
if [ -f proxy/velocity.jar ]; then
  echo "proxy/velocity.jar already exists, skipping."
else
  VV=$(latest_velocity_version) || { echo "Could not look up Velocity. Download it by hand: https://papermc.io/downloads/velocity"; exit 1; }
  download velocity "$VV" proxy/velocity.jar
fi

# Paper (downloaded once, copied into every backend that is missing it)
mkdir -p .jar-cache
for d in */; do
  d=${d%/}
  [ -f "$d/server.properties" ] || continue
  [ "$d" = "proxy" ] && continue
  [ -f "$d/paper.jar" ] && { echo "$d/paper.jar already exists, skipping."; continue; }
  [ -f ".jar-cache/paper-$MC.jar" ] || download paper "$MC" ".jar-cache/paper-$MC.jar" || exit 1
  cp ".jar-cache/paper-$MC.jar" "$d/paper.jar"
  echo "Installed $d/paper.jar"
done

echo
echo "Done. Plugins are not downloaded automatically (see plugins.md for the official pages)."
