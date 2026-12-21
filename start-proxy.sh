#!/usr/bin/env bash
# Copied to proxy/start.sh by setup.sh. Needs velocity.jar in the proxy folder (bash download-jars.sh gets it).
# Restarts automatically if the proxy crashes. A normal "end" does not restart it.
MEM=1G
FLAGS="-XX:+UseG1GC -XX:G1HeapRegionSize=4M -XX:+UnlockExperimentalVMOptions -XX:+ParallelRefProcEnabled -XX:+AlwaysPreTouch -XX:MaxInlineLevel=15"

while true; do
  java -Xms${MEM} -Xmx${MEM} ${FLAGS} -jar velocity.jar
  code=$?
  [ "$code" -eq 0 ] && break
  echo "Proxy exited with code $code. Restarting in 10 seconds. Press Ctrl+C to cancel."
  sleep 10
done
