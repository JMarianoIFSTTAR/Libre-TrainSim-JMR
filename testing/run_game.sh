#!/usr/bin/env bash
# Launch Libre-TrainSim-JMR interactively in a Vulkan window (human test fiche runs).
# Sets up the MESA Vulkan driver validated for the fork + DISPLAY, then calls
# `nix shell` godot and boots `src`. Console output is mirrored to
# testing/results/game.log.
#
# Mesa resolution cascade (R6, reproducibility outside NixOS):
#   1. Flake  : nix build .#mesa          -- pinned revision (flake.lock), the
#                                            reproducible source of truth
#   2. Channel: nix build nixpkgs#mesa    -- fallback when the flake is absent
#   3. Store  : the already-known mesa-26.3.2 store path -- offline fallback
#   else: clear error with remediation.
#
# Usage:
#   ./testing/run_game.sh                    # boot the game (main menu)
#   ./testing/run_game.sh res://Worlds/Signal-Tutorial/Signal-Tutorial.tscn
#                                            # open a world directly (bypasses menus)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

resolve_mesa() {
  # 1. Flake (preferred): pinned nixpkgs revision from flake.lock.
  if [ -f "$REPO_DIR/flake.nix" ]; then
    if MESA="$(nix build "$REPO_DIR#mesa" --no-link --print-out-paths 2>/dev/null)"; then
      echo "MESA (flake):    $MESA" >&2
      echo "$MESA"
      return 0
    fi
    echo "MESA: flake resolution unavailable, trying channel..." >&2
  fi

  # 2. Channel: current nixpkgs, same recipe as the README.
  if MESA="$(nix build nixpkgs#mesa --no-link --print-out-paths 2>/dev/null)"; then
    echo "MESA (channel):  $MESA" >&2
    echo "$MESA"
    return 0
  fi
  echo "MESA: channel resolution unavailable, trying known store path..." >&2

  # 3. Offline fallback: the mesa-26.3.2 store path validated on this machine.
  local KNOWN=/nix/store/xq7vx5p6n47gg3w1xl40933ki5pg0jzp-mesa-26.3.2
  if [ -d "$KNOWN" ]; then
    echo "MESA (store):    $KNOWN" >&2
    echo "$KNOWN"
    return 0
  fi

  echo "ERROR: could not resolve MESA. Run 'nix flake update' in $REPO_DIR and retry, or run once online so the store path is present." >&2
  return 1
}

MESA="$(resolve_mesa)"
ICD="$MESA/share/vulkan/icd.d/intel_icd.x86_64.json"

export DISPLAY="${DISPLAY:-:0}"
export VK_ICD_FILENAMES="$ICD"
export LIBGL_DRIVERS_PATH="$MESA/lib/dri"
export LD_LIBRARY_PATH="$MESA/lib:${LD_LIBRARY_PATH:-}"

cd "$REPO_DIR/src"
mkdir -p ../testing/results

set +e
if [ "$#" -gt 0 ]; then
  nix shell "$REPO_DIR#godot" -c godot --path . --rendering-driver vulkan "$@" \
    2>&1 | tee ../testing/results/game.log | sed "s/\x1b\[[0-9;]*m//g"
else
  nix shell "$REPO_DIR#godot" -c godot --path . --rendering-driver vulkan \
    2>&1 | tee ../testing/results/game.log | sed "s/\x1b\[[0-9;]*m//g"
fi
GODOT_EXIT=${PIPESTATUS[0]}
set -e

echo "GAME EXIT: $GODOT_EXIT" >&2
exit "$GODOT_EXIT"
