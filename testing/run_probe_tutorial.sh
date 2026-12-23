#!/usr/bin/env bash
# Run the "The Basics" tutorial input-chain probes (headless).
# 1) tutorial_basics_probe.gd: loads Tutorials/The Basics + JFR1_Red, dismisses
#    the in-game text boxes and injects the pantograph/engine/doorClose/doorLeft
#    input actions. Exit 0 = OK.
# 2) joypad_binding_probe.gd: asserts the gamepad bindings added for F-TUT-02
#    (pantograph -> joy 8, engine -> joy 9) fire under injected events.
set -euo pipefail

cd "$(dirname "$0")/../src"
mkdir -p ../testing/results

set +e
nix shell nixpkgs#godot_4 -c bash -c '
  godot --headless --path . \
    --script ../testing/probes/tutorial_basics_probe.gd \
    2>&1 | tee ../testing/results/probe_tutorial.log | sed "s/\x1b\[[0-9;]*m//g"
'
GODOT_EXIT=${PIPESTATUS[0]}
set -e

echo "GODOT EXIT (tutorial): $GODOT_EXIT" >&2

if [ "$GODOT_EXIT" -ne 0 ]; then
  echo "PROBE FAIL: godot exited with $GODOT_EXIT" >&2
  exit "$GODOT_EXIT"
fi

if ! grep -q "PROBE OK" ../testing/results/probe_tutorial.log 2>/dev/null; then
  echo "PROBE FAIL: success marker not found" >&2
  exit 1
fi

set +e
nix shell nixpkgs#godot_4 -c bash -c '
  godot --headless --path . \
    --script ../testing/probes/joypad_binding_probe.gd \
    2>&1 | tee ../testing/results/probe_joypad.log | sed "s/\x1b\[[0-9;]*m//g"
'
JOYPAD_EXIT=${PIPESTATUS[0]}
set -e

echo "GODOT EXIT (joypad): $JOYPAD_EXIT" >&2

if [ "$JOYPAD_EXIT" -ne 0 ]; then
  echo "PROBE FAIL: joypad binding probe godot exited with $JOYPAD_EXIT" >&2
  exit "$JOYPAD_EXIT"
fi

if ! grep -q "PROBE OK" ../testing/results/probe_joypad.log 2>/dev/null; then
  echo "PROBE FAIL: joypad success marker not found" >&2
  exit 1
fi

echo "PROBE OK: pantograph / engine / doors input chain works in The Basics; joypad bindings (8/9) verified"
