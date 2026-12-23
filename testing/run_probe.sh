#!/usr/bin/env bash
# Run the deep world-loading probe (Tutorials / Free Driving scenario).
# The probe instantiates the world, spawns the player train and survives
# 900 physics frames. Exit code: 0 = OK.
set -euo pipefail

cd "$(dirname "$0")/../src"
mkdir -p ../testing/results

set +e
nix shell nixpkgs#godot_4 -c bash -c '
  godot --headless --path . \
    --script ../testing/probes/deep_world_probe.gd \
    2>&1 | tee ../testing/results/probe.log | sed "s/\x1b\[[0-9;]*m//g"
'
GODOT_EXIT=${PIPESTATUS[0]}
set -e

if [ "$GODOT_EXIT" -ne 0 ]; then
  echo "PROBE FAIL: godot exited with $GODOT_EXIT" >&2
  exit "$GODOT_EXIT"
fi

# Fail loudly if the probe did not print its success marker.
if ! grep -q "PROBE OK" ../testing/results/probe.log 2>/dev/null; then
  echo "PROBE FAIL: success marker not found" >&2
  exit 1
fi
echo "PROBE OK: world loaded, player spawned, 900 physics frames survived"
