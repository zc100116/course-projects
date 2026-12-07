#!/usr/bin/env bash
# Equivalence check RTL vs gate-level netlist with Yosys' equiv_* passes, the
# open-source counterpart of a commercial LEC (Formality / Conformal):
#   1. gold = RTL, gate = netlist (nangate45 cells read from the liberty functions);
#      both flattened, async resets turned into sync ones on both sides alike.
#   2. equiv_make: pair up gold and gate signals that carry the same name - the ports,
#      the registers, and the internal nets the synthesis kept (compression-tree nodes
#      such as u_pe.u_mac.u_tree.t3_c31_h0_s). Every pair becomes an $equiv cell, i.e.
#      a compare point / cut point.
#   3. equiv_simple -seq: prove every $equiv cell by SAT on its fan-in cone up to the
#      neighbouring cut points (and register boundaries, unrolled a few cycles);
#      equiv_induct: prove the rest by induction over all $equiv cells together.
#   4. equiv_status -assert: fails if any compare point is left unproven.
#
#   lec_equiv.sh TOP RTL_FILELIST NETLIST LOG
set -euo pipefail
TOP=$1 FL=$2 NET=$3 LOG=$4
ROOT=$(cd "$(dirname "$0")/.." && pwd)
LIB=/opt/eda-open/current/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib
RTL=$(sed "s|^|$ROOT/|" "$FL" | tr '\n' ' ')
{
  echo "LEC  gold = RTL ($FL), gate = $NET, top = $TOP"
  echo "     engine: Yosys equiv_make (name-matched compare points) + equiv_simple -seq + equiv_induct"
  start=$(date +%s.%N)
  set +e
  yosys-orfs -l "${LOG%.log}_yosys.log" -q -p "
    read_verilog $RTL
    hierarchy -top $TOP; proc; flatten; opt_clean; async2sync; rename $TOP gold; design -stash gold
    read_liberty -ignore_miss_func $LIB
    read_verilog $NET
    hierarchy -top $TOP; proc; flatten; opt_clean; async2sync; rename $TOP gate; design -stash gate
    design -copy-from gold -as gold gold
    design -copy-from gate -as gate gate
    equiv_make gold gate equiv
    hierarchy -top equiv
    equiv_status
    equiv_simple -seq 2
    equiv_status
    equiv_induct -seq 2
    equiv_status -assert
  " > /dev/null 2>&1
  rc=$?
  set -e
  grep -E "Found [0-9]+ .equiv cells|Of those cells|Equivalence successfully proven|unproven .equiv|ERROR" "${LOG%.log}_yosys.log" | head -30
  echo "result: $([ $rc = 0 ] && echo EQUIVALENT || echo NOT PROVEN)"
  echo "runtime: $(python3 -c "print(round($(date +%s.%N)-$start,1))") s"
} 2>&1 | tee "$LOG"
