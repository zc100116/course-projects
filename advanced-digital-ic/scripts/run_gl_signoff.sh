#!/usr/bin/env bash
# Gate-level sign-off on a routed netlist (run on the VM from the repo root):
#   VCD-based power, then the full cocotb regression with two power-up states of the
#   registers without reset (random, all-zero).
#   [VARIANT=n8_t1p2_v2] [TAG=01_最终版_V2_8x8与16x16] scripts/run_gl_signoff.sh
set -uo pipefail
cd "$(dirname "$0")/.."
source /opt/eda-open/env.sh
export PATH=$PWD/scripts/bin:$PATH
VARIANT=${VARIANT:-n8_t1p2}
TAG=${TAG:-02_初版_V1_8x8实现与验证}
export RES=build/orfs/results/nangate45/sa_top/$VARIANT
export GL_NETLIST=$RES/6_final.v
scripts/run_power.sh outputs/evidence/$TAG/功耗分析 > build/power_$VARIANT.log 2>&1
for m in rand zero; do
  make sim BENCH=sa_top_gl SUFFIX=_init_$m TAG=$TAG PLUSARGS=gl_init=$m \
       TESTCASE=t1_directed_single_tile,t2_modes_and_corners,t3_random_stream,t4_backpressure,t5_tiled_gemm,t6_long_accumulation,t7_small_k_throughput
done > build/gl_regress_$VARIANT.log 2>&1
