#!/bin/sh
set -eu

app="$1"
geometry="$2"
"$app" &
app_pid=$!
trap 'kill "$app_pid" 2>/dev/null || true; wait "$app_pid" 2>/dev/null || true' EXIT

window=
i=0
while [ "$i" -lt 50 ]; do
    kill -0 "$app_pid" 2>/dev/null || break
    window=$(xwininfo -root -tree | awk -v size="$geometry" '$1 ~ /^0x[0-9a-f]+$/ && $0 ~ (" " size "[+-]") {print $1; exit}')
    [ -n "$window" ] && break
    i=$((i + 1))
    sleep 0.1
done
if [ -z "$window" ]; then
    echo "Expected X11 window $geometry did not appear" >&2
    exit 1
fi

sleep 0.4
xwd -silent -id "$window" -out /tmp/window.xwd
convert /tmp/window.xwd /tmp/window.png
identify /tmp/window.png
