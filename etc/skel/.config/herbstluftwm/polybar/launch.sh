#!/usr/bin/env bash
# launch.sh — (re)start polybar for the herbstluftwm session, one bar per monitor.
# Called from ../autostart on login and on every `herbstclient reload`.

CONFIG=~/.config/herbstluftwm/polybar/config.ini
# Per-user log: a shared /tmp file is owned by whoever logged in first, and the
# redirect then fails for everyone else, so their polybar never starts.
LOG=${XDG_RUNTIME_DIR:-/tmp}/polybar-hlwm.log

# Kill any running instance and wait for it to fully exit.
polybar-msg cmd quit >/dev/null 2>&1
killall -q polybar
# Only our own bars: another logged-in user's polybar would keep this loop waiting forever.
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done

# Launch one bar per connected monitor. polybar places a bar by output name (MONITOR=HDMI-A-1);
# the tags module needs herbstluftwm's index for that same screen (HLWM_MONITOR), matched on geometry.
# Passing the index as MONITOR put every bar on the same screen.
if type herbstclient >/dev/null 2>&1; then
    while read -r name geometry _; do
        index=$(herbstclient list_monitors | awk -v g="$geometry" '$2 == g { sub(":", "", $1); print $1; exit }')
        MONITOR=${name%:} HLWM_MONITOR=${index:-0} \
            polybar --reload -c "$CONFIG" main >>"$LOG" 2>&1 &
    done < <(polybar --list-monitors)
else
    polybar --reload -c "$CONFIG" main >>"$LOG" 2>&1 &
fi
