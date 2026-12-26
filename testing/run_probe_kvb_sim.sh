#!/usr/bin/env bash
# Run the KVB end-to-end probe (headless, standalone module, no game scenes).
# The probe builds the trackside + on-board + twin from the Kvb classes and
# checks the event log / counters of a closed-stop-signal scenario
# (KVB-REQ-SIM-008: headless execution, exit code derived from the event log).
set -euo pipefail

cd "$(dirname "$0")/../src"
mkdir -p ../testing/results

set +e
nix shell nixpkgs#godot_4 -c bash -c '
  godot --headless --path . \
    --script ../testing/probes/kvb_sim_probe.gd \
    2>&1 | tee ../testing/results/probe_kvb_sim.log | sed "s/\x1b\[[0-9;]*m//g"
'
GODOT_EXIT=${PIPESTATUS[0]}
set -e

echo "GODOT EXIT (kvb sim): $GODOT_EXIT" >&2

if [ "$GODOT_EXIT" -ne 0 ]; then
  echo "PROBE FAIL: godot exited with $GODOT_EXIT" >&2
  exit "$GODOT_EXIT"
fi

if ! grep -q "PROBE OK" ../testing/results/probe_kvb_sim.log 2>/dev/null; then
  echo "PROBE FAIL: success marker not found" >&2
  exit 1
fi

echo "PROBE OK: KVB closed-stop-signal scenario (event log + counters)"
