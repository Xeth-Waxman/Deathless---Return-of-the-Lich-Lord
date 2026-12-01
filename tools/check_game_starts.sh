#!/bin/zsh
# Starts the game without a window, lets it run for a few seconds, then quits.
# Fails if Godot reports any script or scene errors.
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
"$GODOT" --headless --path . --import 2>&1 | grep -E "SCRIPT ERROR|Parse Error|Failed to load|Compile Error"
LOG=$(mktemp)
"$GODOT" --headless --path . --quit-after 300 >"$LOG" 2>&1
CODE=$?
cat "$LOG"
if [ $CODE -ne 0 ] || grep -qE "SCRIPT ERROR|^ERROR|Parse Error|Failed to load" "$LOG"; then
  echo "GAME START CHECK: FAILED"
  rm -f "$LOG"
  exit 1
fi
rm -f "$LOG"
echo "GAME START CHECK: PASSED"
