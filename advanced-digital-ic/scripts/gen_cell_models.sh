#!/usr/bin/env bash
# Generate behavioural Verilog models of the nangate45 standard cells from the
# liberty file (cell functions + flip-flop groups), for gate-level simulation.
#
# Every flip-flop model also gets a power-up value selected at run time:
#   +gl_init=zero | one | rand | nrand     (no plusarg: the flop starts at X)
# Registers without reset (operand pipeline, shadow chain) are X at time 0 in a
# pure-X simulation; gate-level X-pessimism can then leak that X into logic whose
# real value does not depend on it. A defined power-up value (all-0, all-1, or
# random) models real silicon, where every flop powers up to some 0/1.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
LIB=/opt/eda-open/current/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib
OUT=$ROOT/build/cells/nangate45_cells.v
mkdir -p "$(dirname "$OUT")"
yosys-orfs -q -p "read_liberty -ignore_miss_func $LIB; proc; write_verilog -noattr $OUT"

python3 - "$OUT" <<'EOF'
import re, sys
p = sys.argv[1]
src = open(p).read()
out = []
for mod in re.split(r"(?<=endmodule\n)", src):
    # edge-triggered cells: storage reg IQ plus an optional shadow reg for QN
    if "reg IQ;" in mod and "always @(posedge CK" in mod:
        # the other 1-bit regs (_0_, _00_) are yosys' copy of IQ that drives QN
        shadow = "".join(f"\n      {r} = IQ;" for r in re.findall(r"reg (_\w+_);", mod))
        init = f"""  // power-up value (gate-level simulation only): +gl_init=zero|one|rand|nrand
  reg [8*8:1] gl_init_mode;
  initial if ($value$plusargs("gl_init=%s", gl_init_mode)) begin
      IQ = gl_init_mode == "one"   ? 1'b1 :
           gl_init_mode == "rand"  ? $random :
           gl_init_mode == "nrand" ? ~$random : 1'b0;{shadow}
  end
"""
        mod = mod.replace("endmodule\n", init + "endmodule\n")
    out.append(mod)
open(p, "w").write("".join(out))
EOF
# Integrated clock gates: their liberty statetable is not read by yosys, so the
# models are written here (latch transparent while CK is low, GCK = CK & latch).
for x in 1 2 4 8; do
  cat >> "$OUT" <<EOV

module CLKGATE_X$x (CK, E, GCK);
  input CK, E;
  output GCK;
  reg IQ;
  always @(CK or E) if (!CK) IQ = E;
  assign GCK = CK & IQ;
endmodule

module CLKGATETST_X$x (CK, E, SE, GCK);
  input CK, E, SE;
  output GCK;
  reg IQ;
  always @(CK or E or SE) if (!CK) IQ = E | SE;
  assign GCK = CK & IQ;
endmodule
EOV
done
echo "[gen_cell_models] $OUT ($(grep -c '^module' "$OUT") cells, $(grep -c 'reg \[8\*8:1\] gl_init_mode' "$OUT") flop types with power-up init)"
