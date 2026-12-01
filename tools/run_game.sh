#!/bin/zsh
# Opens the game in a window.
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
exec "$GODOT" --path .
