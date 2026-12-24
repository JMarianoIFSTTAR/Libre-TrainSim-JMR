#!/usr/bin/env bash
# Run the SiFa drive-chain probe (headless) for fiche F-GST-02.
# Loads German-Safety-Tutorials + SiFa.tres + JFR1_Red, EasyMode OFF.
# Phase DRIVE = hold acc+ only (fiche behaviour) ; if stuck, phase RELEASE =
# hold acc+ & brake- to unwind brakeRoll. Exit 0 only if the train moves with
# the fiche inputs alone ("PROBE OK").
set -euo pipefail

cd "$(dirname "$0")/../src"
mkdir -p ../testing/results

set +e
nix shell nixpkgs#godot_4 -c bash -c '
  godot --headless --path . \
    --script ../testing/probes/sifa_drive_probe.gd \
    2>&1 | tee ../testing/results/probe_sifa_drive.log | sed "s/\x1b\[[0-9;]*m//g"
'
GODOT_EXIT=${PIPESTATUS[0]}
set -e

echo "GODOT EXIT (sifa drive): $GODOT_EXIT" >&2

if [ "$GODOT_EXIT" -ne 0 ]; then
  echo "PROBE FAIL: godot exited with $GODOT_EXIT" >&2
  if ! grep -q "PROBE FAIL\|PROBE OK" ../testing/results/probe_sifa_drive.log 2>/dev/null; then
    echo "(no PROBE verdict line in log — crashed before verdict)" >&2
  fi
  exit "$GODOT_EXIT"
fi

if ! grep -q "PROBE OK" ../testing/results/probe_sifa_drive.log 2>/dev/null; then
  echo "PROBE FAIL: success marker not found" >&2
  exit 1
fi

echo "PROBE OK: SiFa scenario drives at a standstill with fiche inputs (acc+ only)"
