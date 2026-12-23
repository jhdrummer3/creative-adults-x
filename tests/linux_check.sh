#!/usr/bin/env bash
# Plays Creative Adults X in a private test setup: its own runtime folder, home,
# D-Bus session, hidden display (Xvfb :87), silent sound server and a stand-in
# for Linda. Nothing reaches your screen, speakers or the screen reader you use.
# It confirms the age check, makes a player, plays two rounds of Dirty Blanks,
# makes a batch of red wine, spins the slots, opens the achievement board and
# quits, saving pictures in tests/shots/.
# Run: nix-shell -p 'python3.withPackages(p:[p.pygobject3])' dbus xvfb pulseaudio xdotool imagemagick --run tests/linux_check.sh
# It tests result/bin/creative-adults-x, so run nix-build first.
set -u
HERE=$(cd "$(dirname "$0")/.." && pwd)
APP=${APP:-$HERE/result/bin/creative-adults-x}
if [ -z "${CAX_PRIVATE:-}" ]; then
  T=$(mktemp -d /tmp/caxtest.XXXX); mkdir -p "$T/run" "$T/home"; chmod 700 "$T/run"
  unset DISPLAY WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS
  CAX_PRIVATE=1 XDG_RUNTIME_DIR="$T/run" HOME="$T/home" XDG_CONFIG_HOME="$T/home/.config" XDG_DATA_HOME="$T/home/.local/share" \
    APP="$APP" T="$T" HERE="$HERE" dbus-run-session -- "$0"; rc=$?
  rm -rf "$T"; exit $rc
fi
case "$XDG_RUNTIME_DIR" in /tmp/caxtest.*) ;; *) echo "Not in the private setup, stopping."; exit 1;; esac
SHOTS=$HERE/tests/shots; mkdir -p "$SHOTS"
LOG=$T/spoken.txt; : > "$LOG"
printf 'pcm.!default { type null }\n' > "$T/asound.conf"; export ALSA_CONFIG_PATH=$T/asound.conf
G=""; FL=""; SPD=""; XVFB=""; PA=""
# Stops only the process numbers this test started, even if it ends early.
cleanup() { kill $G $FL $SPD $XVFB $PA 2>/dev/null; sleep 1; kill -9 $G 2>/dev/null; }
trap cleanup EXIT
pulseaudio -n --daemonize=no --exit-idle-time=-1 -L module-null-sink -L module-native-protocol-unix >/dev/null 2>&1 & PA=$!
python3 "$HERE/tests/fake_linda.py" "$LOG" & FL=$!
Xvfb :87 -screen 0 1280x1000x24 -nolisten tcp >/dev/null 2>&1 & XVFB=$!
mkdir -p "$T/bin"
for b in speech-dispatcher spd-say; do printf '#!/bin/sh\nexit 0\n' > "$T/bin/$b"; chmod +x "$T/bin/$b"; done
python3 "$HERE/tests/fake_speechd.py" "$T/run/speechd.sock" "$LOG" & SPD=$!
export PATH="$T/bin:$PATH" SPEECHD_ADDRESS="unix_socket:$T/run/speechd.sock"
[ "$(command -v speech-dispatcher)" = "$T/bin/speech-dispatcher" ] || { echo "Stand-in not found first, stopping."; exit 1; }
sleep 2
export DISPLAY=:87
k() { for key in "$@"; do xdotool key "$key"; sleep 0.6; done; }
"$APP" >"$T/app.log" 2>&1 & G=$!
sleep 5
import -window root "$SHOTS/0-age.png"
k Return; sleep 1.5                                  # Yes, I am an adult
k Return; sleep 1.5                                  # Make my player
xdotool type --delay 80 "Tester"; sleep 0.5; k Return; sleep 1.5
k Down Return; sleep 3                               # No PIN
import -window root "$SHOTS/1-main.png"
k Return; sleep 1.5                                  # Dirty Blanks
import -window root "$SHOTS/2-blanks-setup.png"
k Return; sleep 2                                    # Start the game
k Return; sleep 2                                    # skip the welcome
k Return; sleep 2                                    # round 1: Tester judges
k Down; sleep 1; import -window root "$SHOTS/3-judge.png"; k Return; sleep 2
k Return; sleep 2                                    # winner said
k Return; sleep 2                                    # Next round
k Return; sleep 2                                    # round 2 card read
k Down; sleep 1; import -window root "$SHOTS/4-hand.png"; k Return; sleep 2
k Return; sleep 2                                    # You played
for i in 1 2; do k Return; sleep 1.5; done           # computer judge reads the 2 answers
k Return; sleep 2                                    # winner said
k Down Return; sleep 1.5                             # Stop the game
k Escape; sleep 1.5                                  # back to the main menu
k Down Return; sleep 3                               # Brew Master Academy
k Return; sleep 1.5                                  # Red Wine
k Down Return; sleep 2                               # Make a Batch
k Return; sleep 2                                    # start
for s in 1 2 3 4 5 6 7 8; do
  k Down; sleep 0.8; [ $s = 2 ] && import -window root "$SHOTS/5-batch.png"; k Return; sleep 2.5; k Return; sleep 1.2
done
sleep 1; import -window root "$SHOTS/6-batch-end.png"
k Return; sleep 1.5
k Escape; sleep 1; k Escape; sleep 1.5               # drink menu, academy
for i in 1 2 3 4 5; do xdotool key Down; sleep 0.2; done; k Return; sleep 3   # casino
k Down Return; sleep 1.5                             # Naughty Slots
k Return; sleep 4                                    # bet 10
import -window root "$SHOTS/7-slots.png"
k Return; sleep 1.5                                  # result heard
k Down Return; sleep 1.5                             # leave the table
k Escape; sleep 1.5                                  # main menu
for i in 1 2 3 4 5 6 7; do xdotool key Down; sleep 0.2; done; k Return; sleep 2   # achievement board
import -window root "$SHOTS/8-achievements.png"
k Escape; sleep 1.5
k Escape; sleep 1.5; k Return; sleep 4               # quit? yes
cp "$LOG" "$SHOTS/spoken.txt"
echo "--- spoken (last 25)"; tail -n 25 "$LOG"
echo "--- app log"; tail -5 "$T/app.log"
P=$XDG_DATA_HOME/SonaGroop/CreativeAdultsX/players/Tester
fail=0
grep -q "for adults only" "$LOG" || { echo "MISSING: age check"; fail=1; }
grep -q "Daily reward: 1000 tokens" "$LOG" || { echo "MISSING: daily reward"; fail=1; }
grep -q "Welcome to Dirty Blanks" "$LOG" || { echo "MISSING: Dirty Blanks"; fail=1; }
grep -q "is the judge" "$LOG" || { echo "MISSING: judge"; fail=1; }
grep -q "You played:" "$LOG" || { echo "MISSING: playing a card"; fail=1; }
grep -q " picked: " "$LOG" || { echo "MISSING: winner"; fail=1; }
grep -q "Let's make Red Wine" "$LOG" || { echo "MISSING: batch start"; fail=1; }
grep -q "Your Red Wine is done" "$LOG" || { echo "MISSING: batch end"; fail=1; }
grep -q "Achievement unlocked" "$LOG" || { echo "MISSING: achievement"; fail=1; }
grep -Eq "You win|You lose" "$LOG" || { echo "MISSING: slots result"; fail=1; }
grep -q "Achievement board" "$LOG" || { echo "MISSING: achievement board"; fail=1; }
grep -q "Goodnight" "$LOG" || { echo "MISSING: goodbye"; fail=1; }
grep -q "^tokens=" "$P/progress.txt" 2>/dev/null || { echo "MISSING: saved tokens"; fail=1; }
grep -q "^ach_batch=1" "$P/progress.txt" 2>/dev/null || { echo "MISSING: saved achievement"; fail=1; }
grep -q "^best_red=" "$P/progress.txt" 2>/dev/null || { echo "MISSING: saved best score"; fail=1; }
[ -f "$P/progress.txt" ] && { echo "--- saved"; grep -E "^(tokens|batches|best_red|stat_casino_play|ach_)" "$P/progress.txt"; }
[ $fail = 0 ] && echo "LINUX CHECK PASSED" || echo "LINUX CHECK FAILED"
exit $fail
