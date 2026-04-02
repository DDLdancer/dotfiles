#!/bin/bash
#
# mouse-warp-on-focus.sh
#
# Warp mouse to the center of the focused window on keyboard-driven
# focus changes. Workaround for i3 < 4.22 which lacks
# "mouse_warping container". If mouse is already inside the newly
# focused window (i.e. the focus was mouse-triggered), the warp is
# skipped so that focus_follows_mouse still works naturally.

PIDFILE="/tmp/mouse-warp-on-focus.pid"

# Kill previous instance and all its children
if [ -f "$PIDFILE" ]; then
    oldpid=$(cat "$PIDFILE" 2>/dev/null)
    if [ -n "$oldpid" ] && kill -0 "$oldpid" 2>/dev/null; then
        # Kill children first, then parent
        pkill -P "$oldpid" 2>/dev/null
        kill "$oldpid" 2>/dev/null
        sleep 0.3
        # Force kill if still alive
        kill -0 "$oldpid" 2>/dev/null && kill -9 "$oldpid" 2>/dev/null
    fi
    rm -f "$PIDFILE"
fi

# Record our PID
echo $$ > "$PIDFILE"

# Clean up children on exit
cleanup() {
    pkill -P $$ 2>/dev/null
    rm -f "$PIDFILE"
}
trap cleanup EXIT INT TERM

i3-msg -t subscribe -m '["window"]' | while read -r event; do
    # Only handle focus events (pure bash, no python fork)
    [[ "$event" == *'"change":"focus"'* ]] || continue

    # Get focused window geometry
    geom=$(xdotool getactivewindow getwindowgeometry --shell 2>/dev/null) || continue
    eval "$geom"
    win_x=$X win_y=$Y win_w=$WIDTH win_h=$HEIGHT

    # Get current mouse position
    mloc=$(xdotool getmouselocation --shell 2>/dev/null) || continue
    eval "$mloc"
    mouse_x=$X mouse_y=$Y

    # Skip if mouse already inside window (mouse-triggered focus)
    if (( mouse_x >= win_x && mouse_x <= win_x + win_w &&
          mouse_y >= win_y && mouse_y <= win_y + win_h )); then
        continue
    fi

    # Keyboard-triggered focus: warp mouse to window center
    xdotool mousemove $(( win_x + win_w / 2 )) $(( win_y + win_h / 2 ))
done
