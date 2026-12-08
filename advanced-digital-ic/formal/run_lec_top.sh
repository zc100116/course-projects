#!/usr/bin/env bash
# Full-array RTL-vs-netlist LEC (register correspondence), positive and negative:
#   1. RTL vs synthesized netlist (1_2_yosys.v)
#   2. RTL vs routed final netlist (6_final.v: + CTS buffers, resizing, hold buffers)
#   3. RTL with an injected PE bug vs the synthesized netlist: must FAIL
set -uo pipefail
cd "$(dirname "$0")/.."
source /opt/eda-open/env.sh
R=build/orfs/results/nangate45/sa_top/n8_t1p2
F=outputs/evidence/s4-impl/formal
mkdir -p $F build/lec_top
sed "s|^rtl/pe/sa_pe.v$|build/lec_neg/rtl/pe/sa_pe.v|" flow/nangate45/sa_top/rtl.f > build/lec_top/rtl_bug.f
timeout 1800 formal/lec_regcorr.sh sa_top flow/nangate45/sa_top/rtl.f $R/1_2_yosys.v $F/lec_top_rtl_vs_synth.log
timeout 1800 formal/lec_regcorr.sh sa_top flow/nangate45/sa_top/rtl.f $R/6_final.v   $F/lec_top_rtl_vs_final.log
timeout 1800 formal/lec_regcorr.sh sa_top build/lec_top/rtl_bug.f      $R/1_2_yosys.v $F/lec_top_bug_vs_synth.log
