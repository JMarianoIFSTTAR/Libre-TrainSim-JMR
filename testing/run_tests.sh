#!/usr/bin/env bash
# Run the gdUnit4 test suite of Libre-TrainSim-JMR headlessly.
# Exit code: 0 = all tests passed; non-zero = errors/failures/orphans.
set -euo pipefail

cd "$(dirname "$0")/../src"
mkdir -p ../testing/results

set +e
nix shell nixpkgs#godot_4 -c bash -c '
  set -o pipefail
  godot --headless --path . \
    -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd \
    -a res://tests \
    --continue \
    --ignoreHeadlessMode \
    2>&1 | tee ../testing/results/tests.log | sed "s/\x1b\[[0-9;]*m//g"
'
GODOT_EXIT=$?
set -e
exit "$GODOT_EXIT"
