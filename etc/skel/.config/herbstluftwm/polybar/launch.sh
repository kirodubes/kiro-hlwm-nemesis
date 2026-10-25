#!/usr/bin/env bash
# launch.sh — (re)start polybar for the herbstluftwm session, one bar per monitor.
# Called from ../autostart on login and on every `herbstclient reload`.

CONFIG=~/.config/herbstluftwm/polybar/config.ini

# Kill any running instance and wait for it to fully exit.
polybar-msg cmd quit >/dev/null 2>&1
killall -q polybar
while pgrep -x polybar >/dev/null; do sleep 0.2; done

# Launch one bar per connected monitor. polybar places a bar by output name (MONITOR=HDMI-A-1);
# the tags module needs herbstluftwm's index for that same screen (HLWM_MONITOR), matched on geometry.
# Passing the index as MONITOR put every bar on the same screen.
if type herbstclient >/dev/null 2>&1; then
    while read -r name geometry _; do
        index=$(herbstclient list_monitors | awk -v g="$geometry" '$2 == g { sub(":", "", $1); print $1; exit }')
        MONITOR=${name%:} HLWM_MONITOR=${index:-0} \
            polybar --reload -c "$CONFIG" main >>/tmp/polybar-hlwm.log 2>&1 &
    done < <(polybar --list-monitors)
else
    polybar --reload -c "$CONFIG" main >>/tmp/polybar-hlwm.log 2>&1 &
fi
