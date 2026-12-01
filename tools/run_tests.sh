#!/bin/zsh
# Runs every automated test from the command line, without opening a window.
# Exit code 0 means every test passed, no test was empty or pending, and no
# script had an error. (GUT on its own silently skips a test file that fails
# to load, and counts empty or pending tests as passing, so we check for both.)
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
ERRORS="SCRIPT ERROR|Parse Error|Failed to load script|Compile Error"
# Refresh Godot's import cache so new scripts and class names are known.
IMPORT_LOG=$(mktemp)
"$GODOT" --headless --path . --import >"$IMPORT_LOG" 2>&1
if grep -qE "$ERRORS" "$IMPORT_LOG"; then
  grep -E "$ERRORS" "$IMPORT_LOG"
  echo "TESTS: FAILED - Godot reported script errors while importing."
  rm -f "$IMPORT_LOG"
  exit 1
fi
rm -f "$IMPORT_LOG"
LOG=$(mktemp)
"$GODOT" --headless --path . -s res://addons/gut/gut_cmdln.gd 2>&1 | tee "$LOG"
CODE=${pipestatus[1]}
if grep -qE "$ERRORS" "$LOG"; then
  echo ""
  echo "TESTS: FAILED - a script has an error (see SCRIPT ERROR lines above)."
  rm -f "$LOG"
  exit 1
fi
if grep -qE "\[(Risky|Pending)\]" "$LOG"; then
  echo ""
  echo "TESTS: FAILED - some tests are empty or pending (see [Risky]/[Pending] above)."
  rm -f "$LOG"
  exit 1
fi
rm -f "$LOG"
if [ $CODE -ne 0 ]; then
  echo "TESTS: FAILED"
  exit $CODE
fi
echo "TESTS: PASSED"
