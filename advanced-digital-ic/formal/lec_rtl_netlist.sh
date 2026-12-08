#!/usr/bin/env bash
# Equivalence check: RTL vs gate-level netlist (nangate45 cells), with ABC's
# sequential equivalence engine (dprove):
#   1. Yosys builds a miter of the RTL (gold) and the netlist (gate; cells from
#      the liberty functions), both flattened; every register of both sides starts
#      at 0 (common reset state).
#   2. ABC dprove on the single-output miter: register correspondence + SAT sweeping
#      + induction (+ PDR if needed). "Property proved" = miter output is 0 for all input sequences.
#
#   lec_rtl_netlist.sh TOP RTL_FILELIST NETLIST LOG
set -euo pipefail
TOP=$1 FL=$2 NET=$3 LOG=$4
ROOT=$(cd "$(dirname "$0")/.." && pwd)
LIB=/opt/eda-open/current/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib
WD=$(mktemp -d)
RTL=$(sed "s|^|$ROOT/|" "$FL" | tr '\n' ' ')
{
  echo "LEC  gold = RTL ($FL), gate = $NET, top = $TOP"
  echo "     engine: Yosys miter + ABC dprove (register correspondence, SAT sweeping, induction, PDR)"
  start=$(date +%s.%N)
  yosys-orfs -q -l "$WD/yosys.log" -p "
    read_verilog $RTL
    hierarchy -top $TOP; proc; flatten; opt_clean; async2sync; rename $TOP gold; design -stash gold
    read_liberty -ignore_miss_func $LIB
    read_verilog $NET
    hierarchy -top $TOP; proc; flatten; opt_clean; async2sync; rename $TOP gate; design -stash gate
    design -copy-from gold -as gold gold
    design -copy-from gate -as gate gate
    miter -equiv -flatten gold gate miter
    hierarchy -top miter; techmap; opt -fast; dffunmap; setundef -init -zero; aigmap; write_aiger -zinit $WD/miter.aig
  " >/dev/null 2>&1
  abc-orfs -c "read $WD/miter.aig; strash; print_stats; dprove -v" 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -v "^ABC command line"
  echo "runtime: $(python3 -c "print(round($(date +%s.%N)-$start,1))") s"
} 2>&1 | tee "$LOG"
rm -rf "$WD"
grep -qE "Property proved|Networks are equivalent" "$LOG"
