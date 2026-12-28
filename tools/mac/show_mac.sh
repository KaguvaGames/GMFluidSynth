#!/bin/bash
# Makes a film on the Mac (show_mac.sh [work dir] [band or piano]), after autotest_mac.sh has built the demo: pictures (show/0000.png...) and the song
# (show/sound.wav) in the runner's save folder. Nothing is played.
D="${1:-/tmp/gmx_fluidsynth}/bin/game.ios"; RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
S="$HOME/Library/Application Support/com.yoyogames.macyoyorunner/show"; rm -rf "$S"; L=/tmp/gmfs_show.log; rm -f $L
open -n -a "$RT/mac/YoYo Runner.app" --env GMFS_SHOW="${2:-band}" --stdout $L --stderr $L --args -game "$D"
for i in $(seq 60); do pgrep -f "game $D" >/dev/null && break; sleep 1; done; sleep 2; for i in $(seq 1500); do pgrep -f "game $D" >/dev/null || break; sleep 1; done
pkill -f "game $D"; grep -A6 "ERROR" $L | head -20; grep "failed" $L | head; ls "$S" | wc -l; echo "film done"
