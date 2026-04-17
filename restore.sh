#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
	echo "usage: restore.sh <images-dir>"
	echo "  restores a previously checkpointed tmux server"
	exit 1
fi

IMAGES_DIR="$1"

if [ ! -d "$IMAGES_DIR" ]; then
	echo "error: images directory '$IMAGES_DIR' not found"
	exit 1
fi

if ! tmux list-sessions &>/dev/null; then
	echo "no tmux server running -- good, safe to restore"
else
	echo "warning: tmux server already running. restore may fail."
fi

echo "restoring from $IMAGES_DIR"

criu restore \
	--images-dir "$IMAGES_DIR" \
	--restore-detached \
	-vvv \
	-o "$IMAGES_DIR/restore.log"

echo "done. attach with: tmux attach"
