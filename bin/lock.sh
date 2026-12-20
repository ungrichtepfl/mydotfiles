#!/usr/bin/env bash
# Run by xss-lock (on idle, before sleep and on "loginctl lock-session").

BLANK='#00000000'
CLEAR='#ffffff22'
DEFAULT='#21857aee'
TEXT='#21857aee'
WRONG='#10403bbb'
VERIFYING='#21857abb'

options=(
    --insidever-color="$CLEAR"
    --ringver-color="$VERIFYING"

    --insidewrong-color="$CLEAR"
    --ringwrong-color="$WRONG"

    --inside-color="$BLANK"
    --ring-color="$DEFAULT"
    --line-color="$BLANK"
    --separator-color="$DEFAULT"

    --verif-color="$TEXT"
    --wrong-color="$TEXT"
    --time-color="$TEXT"
    --date-color="$TEXT"
    --layout-color="$TEXT"
    --keyhl-color="$WRONG"
    --bshl-color="$WRONG"

    --screen 1
    --blur 5
    --clock
    --indicator
    --time-str="%H:%M:%S"
    --date-str="%A, %d-%m-%Y"
    --keylayout 1
)

# Before sleep, xss-lock holds the sleep until we close this fd, which we do once
# the forking i3lock has locked. Otherwise xss-lock treats our exit as unlock.
if [[ -e /dev/fd/${XSS_SLEEP_LOCK_FD:--1} ]]; then
    kill_i3lock() { pkill -xu "$EUID" "$@" i3lock; }
    trap kill_i3lock TERM INT
    i3lock "${options[@]}" {XSS_SLEEP_LOCK_FD}<&-
    exec {XSS_SLEEP_LOCK_FD}<&-
    while kill_i3lock -0; do sleep 0.5; done
else
    trap 'kill %%' TERM INT
    i3lock -n "${options[@]}" &
    wait
fi
