#!/usr/bin/env bash
# RTL vs gate-level netlist: combinational equivalence with register correspondence
# (the method of commercial LEC tools), see lec_regcorr.py.
#   1. Yosys: RTL (gold) and netlist (gate, nangate45 cells from the liberty functions)
#      each flattened; clock gates folded into flop enables on both sides (icg_fold.py);
#      async set/reset -> sync (async2sync_map.v), enables unmapped, written as AIGER + name map
#   2. lec_regcorr.py: pair registers by name, cut them, build a combinational miter
#      with one output per compare point
#   3. ABC iprove: prove every miter output constant 0 (a failing output is a
#      counterexample; its name is looked up in *_points.txt)
#
#   [CHPARAM="N 16"] lec_regcorr.sh TOP RTL_FILELIST NETLIST LOG
#   (CHPARAM: RTL top-level parameter overrides, e.g. for the 16x16 netlist)
set -euo pipefail
TOP=$1 FL=$2 NET=$3 LOG=$4
ROOT=$(cd "$(dirname "$0")/.." && pwd)
LIB=/opt/eda-open/current/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib
RTL=$(sed "s|^|$ROOT/|" "$FL" | tr '\n' ' ')
WD=$(mktemp -d)
STUB=$ROOT/formal/icg_stub.v
PRE="proc; flatten; opt_clean"
POST="techmap; dffunmap; techmap -map $ROOT/formal/async2sync_map.v; dffunmap; opt_clean; aigmap"
{
  echo "LEC  gold = RTL ($FL), gate = $NET, top = $TOP"
  echo "     method: clock gates folded into enables, register correspondence by name + combinational check of every compare point (ABC iprove)"
  start=$(date +%s.%N)
  CP=""
  [ -n "${CHPARAM:-}" ] && CP="-chparam ${CHPARAM}"
  yosys-orfs -q -p "read_verilog -lib $STUB; read_verilog $RTL; hierarchy -top $TOP $CP; $PRE;
                    write_json $WD/gold.json" > /dev/null
  python3 "$ROOT/formal/icg_fold.py" $WD/gold.json $WD/gold_f.json | sed 's/^/gold: /'
  yosys-orfs -q -p "read_json $WD/gold_f.json; hierarchy -top $TOP; $POST;
                    write_aiger -ascii -map $WD/gold.map $WD/gold.aag" > /dev/null
  # gate: opt_merge folds the two identical storage regs of each liberty cell model
  # (IQ, and the copy that drives QN) into one
  yosys-orfs -q -p "read_liberty -ignore_miss_func $LIB; read_verilog -lib $STUB; read_verilog $NET;
                    hierarchy -top $TOP; $PRE; write_json $WD/gate.json" > /dev/null
  python3 "$ROOT/formal/icg_fold.py" $WD/gate.json $WD/gate_f.json | sed 's/^/gate: /'
  yosys-orfs -q -p "read_json $WD/gate_f.json; hierarchy -top $TOP; $POST; opt_merge;
                    write_aiger -ascii -map $WD/gate.map $WD/gate.aag" > /dev/null
  echo "yosys: $(python3 -c "print(round($(date +%s.%N)-$start,1))") s"
  python3 "$ROOT/formal/lec_regcorr.py" $WD/gold.aag $WD/gold.map $WD/gate.aag $WD/gate.map \
          ${LOG%.log}_miter.aig "${LOG%.log}_points.txt"
  abc-orfs -c "read ${LOG%.log}_miter.aig; strash; print_stats; iprove -v" 2>&1 | sed 's/\x1b\[[0-9;]*m//g' \
      | grep -v "^ABC command line" | tee "$WD/abc.log"
  if grep -q "^UNSATISFIABLE" "$WD/abc.log"; then
    echo "RESULT: EQUIVALENT (all compare points proven)"
  else
    k=$(grep -o "output = [0-9]*" "$WD/abc.log" | head -1 | grep -o "[0-9]*$" || true)
    echo "RESULT: NOT EQUIVALENT - failing compare point: $(sed -n "$((k + 1))p" "${LOG%.log}_points.txt")"
  fi
  echo "runtime: $(python3 -c "print(round($(date +%s.%N)-$start,1))") s"
} 2>&1 | tee "$LOG"
[ -n "${KEEP:-}" ] && cp -r "$WD"/. "$KEEP"/   # KEEP=<dir>: keep the AIGER/JSON intermediates
rm -rf "$WD"
