#!/usr/bin/env bash
# Copied into each backend folder as start.sh.
# Needs paper.jar in this folder (bash download-jars.sh gets it). Minecraft 26.3 needs Java 25.
# Restarts automatically if the server crashes. A normal "stop" does not restart it.
MEM=2G
# Aikar's recommended JVM flags for Paper servers (https://docs.papermc.io/paper/aikars-flags)
FLAGS="-XX:+AlwaysPreTouch -XX:+DisableExplicitGC -XX:+ParallelRefProcEnabled -XX:+PerfDisableSharedMem -XX:+UnlockExperimentalVMOptions -XX:+UseG1GC -XX:G1HeapRegionSize=8M -XX:G1HeapWastePercent=5 -XX:G1MaxNewSizePercent=40 -XX:G1MixedGCCountTarget=4 -XX:G1MixedGCLiveThresholdPercent=90 -XX:G1NewSizePercent=30 -XX:G1RSetUpdatingPauseTimePercent=5 -XX:G1ReservePercent=20 -XX:InitiatingHeapOccupancyPercent=15 -XX:MaxGCPauseMillis=200 -XX:MaxTenuringThreshold=1 -XX:SurvivorRatio=32 -Dusing.aikars.flags=https://mcflags.emc.gs -Daikars.new.flags=true"

while true; do
  java -Xms${MEM} -Xmx${MEM} ${FLAGS} -jar paper.jar nogui
  code=$?
  [ "$code" -eq 0 ] && break
  echo "Server exited with code $code. Restarting in 10 seconds. Press Ctrl+C to cancel."
  sleep 10
done
