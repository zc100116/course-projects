#!/usr/bin/env bash
# Full-array RTL-vs-netlist LEC (register correspondence, clock gates folded), positive
# and negative:
#   1. RTL vs synthesized netlist (1_2_yosys.v)
#   2. RTL vs routed final netlist (6_final.v: + CTS buffers and cloned clock gates,
#      resizing, hold buffers)
#   3. RTL with an injected clock-gating bug (the sh clock enable misses sh_v_in, so a
#      result shifting up from below is dropped) vs the synthesized netlist: must FAIL
#
#   [VARIANT=n8_t1p2_v2] [TAG=01_最终版_V2_8x8与16x16] [N=8] formal/run_lec_top.sh
set -uo pipefail
cd "$(dirname "$0")/.."
source /opt/eda-open/env.sh
VARIANT=${VARIANT:-n8_t1p2_v2}
TAG=${TAG:-01_最终版_V2_8x8与16x16}
N=${N:-8}
R=build/orfs/results/nangate45/sa_top/$VARIANT
F=outputs/evidence/$TAG/形式等价验证
mkdir -p $F build/lec_top/rtl/pe
export CHPARAM="N $N"
sed 's/wire        sh_en = load | sh_v_in;/wire        sh_en = load;/' rtl/pe/sa_pe.v > build/lec_top/rtl/pe/sa_pe.v
grep -q "sh_en = load;" build/lec_top/rtl/pe/sa_pe.v || { echo "bug injection failed"; exit 1; }
sed "s|^rtl/pe/sa_pe.v$|build/lec_top/rtl/pe/sa_pe.v|" flow/nangate45/sa_top/rtl.f > build/lec_top/rtl_bug.f
timeout 3600 formal/lec_regcorr.sh sa_top flow/nangate45/sa_top/rtl.f $R/1_2_yosys.v $F/lec_${VARIANT}_rtl_vs_synth.log
timeout 3600 formal/lec_regcorr.sh sa_top flow/nangate45/sa_top/rtl.f $R/6_final.v   $F/lec_${VARIANT}_rtl_vs_final.log
[ "$N" = 8 ] && timeout 3600 formal/lec_regcorr.sh sa_top build/lec_top/rtl_bug.f $R/1_2_yosys.v $F/lec_${VARIANT}_bug_vs_synth.log
exit 0
