#!/usr/bin/env bash
# VCD-based post-route power of the 8x8 array (run on the VM, from the repo root):
#   1. gate-level simulation of the routed netlist running the power workload
#      (tb test p1_power_workload) at the implementation clock, 1.2 ns, with a dump
#   2. FST -> VCD
#   3. OpenSTA report_power: default activity vs. VCD activity of the streaming window
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd); cd "$ROOT"
OUT=${1:-outputs/evidence/02_初版_V1_8x8实现与验证/功耗分析}
RES=${RES:-build/orfs/results/nangate45/sa_top/n8_t1p2}
export GL_NETLIST=$RES/6_final.v
PY=/opt/eda-open/python-env-20261204/bin/python3
mkdir -p "$OUT" build/power
export PATH=$ROOT/scripts/bin:$PATH
[ "${SKIP_SIM:-0}" = 1 ] || SA_CLK_NS=1.2 $PY tb/run.py sa_top_gl --waves --plusarg gl_init=rand --testcase p1_power_workload \
    2>&1 | tee "$OUT/power_workload_sim.log"
[ "${SKIP_SIM:-0}" = 1 ] || /opt/oss-cad-suite-20260727/bin/fst2vcd build/sim/sa_top_gl/sa_top.fst -o build/power/p1.vcd
# streaming window from the test log ("streaming T0..T1 ns"), converted to the VCD unit (ps)
read T0 T1 < <(grep -o "streaming [0-9.]*\.\.[0-9.]* ns" "$OUT/power_workload_sim.log" | sed 's/streaming //; s/ ns//; s/\.\./ /')
P0=$(python3 -c "print(int($T0*1000))"); P1=$(python3 -c "print(int($T1*1000))")
echo "[run_power] window $T0 .. $T1 ns"
ODB=$RES/6_final.odb SDC=$RES/6_final.sdc SPEF=$RES/6_final.spef VCD=build/power/p1.vcd T0=$P0 T1=$P1 \
OUT=$OUT/power_report.txt openroad -no_init -no_splash -exit scripts/power_vcd.tcl 2>&1 | tee "$OUT/power_sta.log"
