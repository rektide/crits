#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
	echo "usage: checkpoint.sh <session-name> [images-dir]"
	echo "  snapshots the tmux server (all sessions) --leave-running"
	exit 1
fi

SESSION="$1"
IMAGES_DIR="${2:-checkpoints/${SESSION}}"

if ! tmux has-session -t "$SESSION" 2>/dev/null; then
	echo "error: tmux session '$SESSION' not found"
	exit 1
fi

PID=$(tmux display-message -t "$SESSION" -p '#{pid}')

if [ -z "$PID" ]; then
	echo "error: could not get tmux server pid for session '$SESSION'"
	exit 1
fi

mkdir -p "$IMAGES_DIR"

echo "checkpointing tmux server pid=$PID (session: $SESSION) -> $IMAGES_DIR"

criu dump \
	--tree "$PID" \
	--images-dir "$IMAGES_DIR" \
	--leave-running \
	-vvv \
	-o "$IMAGES_DIR/dump.log"

echo "done. images in $IMAGES_DIR"
