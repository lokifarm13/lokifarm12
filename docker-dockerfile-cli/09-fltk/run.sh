#!/usr/bin/env bash
set -euo pipefail

display="${DISPLAY:?Запустите скрипт из терминала WSL с работающим WSLg}"
if [[ ! "$display" =~ ^:([0-9]+)([.][0-9]+)?$ ]]; then
    echo "Нужен локальный X11-дисплей, например :0." >&2
    exit 1
fi
socket_dir=/mnt/wslg/.X11-unix
socket_id="${BASH_REMATCH[1]}"
if [[ ! -S "$socket_dir/X$socket_id" ]]; then
    socket_dir=/tmp/.X11-unix
fi
if [[ ! -S "$socket_dir/X$socket_id" ]]; then
    echo "X11-сокет для $display не найден." >&2
    exit 1
fi

args=(
    --rm --network none --cap-drop ALL --security-opt no-new-privileges
    --user "$(id -u):$(id -g)"
    -e "DISPLAY=$display"
    --mount "type=bind,src=$socket_dir,dst=/tmp/.X11-unix,readonly"
)
if [[ -n "${XAUTHORITY:-}" && -r "$XAUTHORITY" ]]; then
    args+=(--mount "type=bind,src=$XAUTHORITY,dst=/tmp/host.xauth,readonly" -e XAUTHORITY=/tmp/host.xauth)
fi
exec docker run "${args[@]}" lokilab-fltk
