#!/bin/bash
#
# i3blocks-status.sh
#
# i3 4.17.1's i3bar SIGSTOPs the status command when the bar is hidden
# (fullscreen, i3lock, DPMS / screensaver, output changes). SIGCONT is
# sometimes lost — especially with dual monitors — so i3blocks stays
# frozen (ps STAT=T) until i3 is restarted.
#
# SIGSTOP cannot be ignored. The i3bar protocol lets us disable it by
# setting stop_signal/cont_signal to 0.
#
# See: https://github.com/i3/i3/issues/3242
#      https://i3wm.org/docs/i3bar-protocol.html
#
i3blocks "$@" | stdbuf -oL sed -u '1s/}/,"stop_signal":0,"cont_signal":0}/'
