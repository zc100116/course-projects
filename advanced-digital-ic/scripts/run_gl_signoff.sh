#!/usr/bin/env bash
# Gate-level sign-off on the routed 8x8 netlist (run on the VM from the repo root):
#   VCD-based power, then the full cocotb regression with two power-up states of the
#   registers without reset (random, all-zero).
set -uo pipefail
cd "$(dirname "$0")/.."
source /opt/eda-open/env.sh
export PATH=$PWD/scripts/bin:$PATH
scripts/run_power.sh > build/power.log 2>&1
for m in rand zero; do
  make sim BENCH=sa_top_gl SUFFIX=_init_$m TAG=s4-impl PLUSARGS=gl_init=$m \
       TESTCASE=t1_directed_single_tile,t2_modes_and_corners,t3_random_stream,t4_backpressure,t5_tiled_gemm,t6_long_accumulation
done > build/gl_regress.log 2>&1
