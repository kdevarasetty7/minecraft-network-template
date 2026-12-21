#!/usr/bin/env bash
# Checks your network for the mistakes that cause 90% of problems.
# Usage: bash doctor.sh        (run after setup.sh, jars and plugins, before opening the server)
cd "$(dirname "$0")"
FAIL=0; WARN=0
ok()   { echo "  [ OK ] $*"; }
warn() { echo "  [WARN] $*"; WARN=$((WARN+1)); }
bad()  { echo "  [FAIL] $*"; FAIL=$((FAIL+1)); }
prop() { grep -E "^$2=" "$1/server.properties" 2>/dev/null | head -1 | cut -d= -f2-; }
has_plugin() { ls "$1/plugins" 2>/dev/null | grep -qi "$2"; }

echo "== Java =="
if command -v java >/dev/null; then
  JV=$(java -version 2>&1 | sed -n 's/.*version "\([0-9]*\).*/\1/p' | head -1)
  if [ "${JV:-0}" -ge 25 ]; then ok "Java $JV"; else warn "Java ${JV:-unknown} found. Minecraft 26.3 (Paper) needs Java 25."; fi
else
  bad "Java not found. Install Java 25."
fi

echo "== Proxy =="
if [ ! -d proxy ]; then bad "proxy/ missing. Run: bash setup.sh"; else
  [ -f proxy/velocity.jar ] && ok "velocity.jar present" || bad "proxy/velocity.jar missing. Run: bash download-jars.sh"
  [ -f proxy/forwarding.secret ] && ok "forwarding.secret present" || bad "proxy/forwarding.secret missing. Run: bash setup.sh"
  if [ -f proxy/velocity.toml ]; then
    grep -Eq '^player-info-forwarding-mode *= *"modern"' proxy/velocity.toml && ok "modern forwarding on" || bad 'velocity.toml: player-info-forwarding-mode must be "modern"'
    grep -Eq '^try *= *\["login"\]' proxy/velocity.toml && ok 'new players land on "login"' || warn 'velocity.toml: try should be ["login"] so everyone must authenticate first'
    grep -Eq '^online-mode *= *false' proxy/velocity.toml && ok "offline (cracked) mode on" || warn "velocity.toml: online-mode is not false. Cracked and Eaglercraft players cannot join."
  else bad "proxy/velocity.toml missing"; fi
  for p in ViaVersion ViaBackwards ViaRewind Eagler LuckPerms; do
    has_plugin proxy "$p" && ok "proxy plugin: $p" || warn "proxy/plugins has no $p (see plugins.md)"
  done
fi

echo "== Backends =="
PORTS=""
for d in */; do
  d=${d%/}
  [ "$d" = proxy ] && continue
  [ -f "$d/server.properties" ] || continue
  echo "-- $d"
  port=$(prop "$d" server-port)
  case " $PORTS " in *" $port "*) bad "$d: port $port is used by another server";; *) PORTS="$PORTS $port"; ok "port $port";; esac
  [ "$(prop "$d" server-ip)" = "127.0.0.1" ] && ok "bound to 127.0.0.1" || bad "$d: server-ip must be 127.0.0.1 (otherwise players can skip the login)"
  [ "$(prop "$d" online-mode)" = "false" ] && ok "online-mode=false (required behind the proxy)" || bad "$d: online-mode must be false"
  [ "$(prop "$d" enforce-secure-profile)" = "false" ] && ok "enforce-secure-profile=false" || warn "$d: set enforce-secure-profile=false (chat errors otherwise)"
  vd=$(prop "$d" view-distance); [ "${vd:-10}" -le 10 ] && ok "view-distance $vd" || warn "$d: view-distance $vd is high for Eaglercraft players (use 6 to 8)"
  [ -f "$d/paper.jar" ] && ok "paper.jar present" || bad "$d: paper.jar missing. Run: bash download-jars.sh"
  if [ -f "$d/config/paper-global.yml" ] && [ -f proxy/forwarding.secret ]; then
    s=$(grep -o "secret: '[^']*'" "$d/config/paper-global.yml" | cut -d"'" -f2)
    [ "$s" = "$(cat proxy/forwarding.secret)" ] && ok "forwarding secret matches" || bad "$d: secret in config/paper-global.yml does not match proxy/forwarding.secret"
  else bad "$d: config/paper-global.yml missing"; fi
  if [ -f proxy/velocity.toml ]; then
    grep -Eq "^[^#]*127\.0\.0\.1:$port\"" proxy/velocity.toml && ok "registered in velocity.toml" || bad "$d: port $port is not listed under [servers] in proxy/velocity.toml"
  fi
  grep -qi '^eula=true' "$d/eula.txt" 2>/dev/null && ok "EULA accepted" || warn "$d: eula.txt not accepted yet (start once, then set eula=true if you agree)"
done
if [ -d login ]; then
  has_plugin login authme && ok "login: AuthMe installed" || bad "login: AuthMe missing. Without it anyone can join as any player (including your owner)."
else
  bad "login/ missing. Cracked servers need a login server."
fi

echo
echo "Result: $FAIL problem(s), $WARN warning(s)."
[ "$FAIL" -eq 0 ] && echo "No blocking problems found." || echo "Fix the [FAIL] lines before opening the server."
exit $([ "$FAIL" -eq 0 ] && echo 0 || echo 1)
