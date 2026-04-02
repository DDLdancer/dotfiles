#!/bin/bash
# Toggle continuous mouse scrolling
# Usage: mouse-scroll.sh <4|5>  (4=scroll up, 5=scroll down)
#
# - If no scroll is running: start scrolling in given direction
# - If scroll is running in SAME direction: stop it (toggle off)
# - If scroll is running in OTHER direction: stop it and start new direction

PIDFILE="/tmp/mouse-scroll.pid"
DIRFILE="/tmp/mouse-scroll.dir"
BUTTON="$1"

if [[ -z "$BUTTON" ]]; then
    echo "Usage: $0 <4|5|stop>" >&2
    exit 1
fi

# "stop" = unconditionally stop any running scroll
if [[ "$BUTTON" == "stop" ]]; then
    if [[ -f "$PIDFILE" ]]; then
        oldpid=$(cat "$PIDFILE")
        kill "$oldpid" 2>/dev/null
        sleep 0.05
        kill -9 "$oldpid" 2>/dev/null
        rm -f "$PIDFILE" "$DIRFILE"
    fi
    exit 0
fi

stop_scroll() {
    if [[ -f "$PIDFILE" ]]; then
        oldpid=$(cat "$PIDFILE")
        if kill -0 "$oldpid" 2>/dev/null; then
            kill "$oldpid" 2>/dev/null
            sleep 0.05
            kill -9 "$oldpid" 2>/dev/null
        fi
        rm -f "$PIDFILE" "$DIRFILE"
    fi
}

# Check if already scrolling
if [[ -f "$PIDFILE" ]]; then
    oldpid=$(cat "$PIDFILE")
    if kill -0 "$oldpid" 2>/dev/null; then
        olddir=$(cat "$DIRFILE" 2>/dev/null)
        if [[ "$olddir" == "$BUTTON" ]]; then
            # Same direction: toggle off
            stop_scroll
            exit 0
        else
            # Different direction: stop old, start new
            stop_scroll
        fi
    else
        # Stale pidfile
        rm -f "$PIDFILE" "$DIRFILE"
    fi
fi

# Start scrolling in background
echo "$BUTTON" > "$DIRFILE"
(
    echo $BASHPID > "$PIDFILE"
    while true; do
        xdotool click "$BUTTON"
        sleep 0.05
    done
) &
disown
