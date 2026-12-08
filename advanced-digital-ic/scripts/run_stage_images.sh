#!/usr/bin/env bash
# Layout images of every ORFS stage of one run (OpenROAD offscreen), see stage_images.tcl.
#   run_stage_images.sh RESULTS_DIR OUT_DIR
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
R=$1 OUT=$2
mkdir -p "$OUT"
for s in floorplan:2_floorplan place_gp:3_3_place_gp place:3_place cts:4_cts grt:5_1_grt route:5_route final:6_final; do
  STAGE=${s%%:*} ODB=$R/${s#*:}.odb
  STAGE_ODB=$ODB STAGE=$STAGE OUT_DIR=$OUT PX=${PX:-1600} QT_QPA_PLATFORM=offscreen \
      openroad -no_init -no_splash -exit "$ROOT/scripts/stage_images.tcl" 2>&1 | grep "stage_images\|ERROR" || true
done
