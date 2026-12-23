#!/usr/bin/env bash
# Launch Libre-TrainSim-JMR interactively in a Vulkan window (human test fiche runs).
# Sets up the MESA Vulkan driver validated on this machine (see git history of
# the Q3 autopilot live runs) + DISPLAY, then calls `nix shell nixpkgs#godot_4 -c
# godot --path src`. Console output is mirrored to testing/results/game.log.
#
# Usage:
#   ./testing/run_game.sh                    # boot the game (main menu)
#   ./testing/run_game.sh res://Worlds/Signal-Tutorial/Signal-Tutorial.tscn
#                                            # open a world directly (bypasses menus)
set -euo pipefail

MESA=/nix/store/xq7vx5p6n47gg3w1xl40933ki5pg0jzp-mesa-26.3.2
ICD=$MESA/share/vulkan/icd.d/intel_icd.x86_64.json

export DISPLAY="${DISPLAY:-:0}"
export VK_ICD_FILENAMES="$ICD"
export LIBGL_DRIVERS_PATH="$MESA/lib/dri"
export LD_LIBRARY_PATH="$MESA/lib:${LD_LIBRARY_PATH:-}"

cd "$(dirname "$0")/../src"
mkdir -p ../testing/results

set +e
if [ "$#" -gt 0 ]; then
  nix shell nixpkgs#godot_4 -c godot --path . --rendering-driver vulkan "$@" \
    2>&1 | tee ../testing/results/game.log | sed "s/\x1b\[[0-9;]*m//g"
else
  nix shell nixpkgs#godot_4 -c godot --path . --rendering-driver vulkan \
    2>&1 | tee ../testing/results/game.log | sed "s/\x1b\[[0-9;]*m//g"
fi
GODOT_EXIT=${PIPESTATUS[0]}
set -e

echo "GAME EXIT: $GODOT_EXIT" >&2
exit "$GODOT_EXIT"
