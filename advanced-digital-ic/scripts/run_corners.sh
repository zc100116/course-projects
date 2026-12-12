#!/usr/bin/env bash
# Multi-corner post-route STA of a routed ORFS result (run on the VM, from the repo root):
#   run_corners.sh RESULTS_DIR OUT_DIR
# Corners: Nangate Open Cell Library slow / typical / fast (the slow and fast libraries
# come with the OpenROAD test suite; the typical one is the ORFS platform library).
#   ss : SlowSlow 0.95 V 125 C   (setup, f_max)     tt : TypTyp 1.10 V 25 C
#   ff : FastFast 1.25 V   0 C   (hold)
set -euo pipefail
RES=$1 OUT=$2
T=/opt/eda-open/current/tools/OpenROAD/test/Nangate45
P=/opt/eda-open/current/flow/platforms/nangate45/lib
mkdir -p "$OUT"
declare -A LIBS=([ss]=$T/Nangate45_slow.lib [tt]=$P/NangateOpenCellLibrary_typical.lib [ff]=$T/Nangate45_fast.lib)
declare -A PVT=([ss]="SS 0.95V 125C" [tt]="TT 1.10V 25C" [ff]="FF 1.25V 0C")
SUM=$OUT/corners_summary.txt
period=$(grep -m1 -o "create_clock.*-period [0-9.]*" "$RES/6_final.sdc" | grep -o "[0-9.]*$")
printf "%-6s %-14s %10s %10s %10s %10s %10s %10s %10s %11s\n" corner PVT "WNS" "TNS" "r2r setup" "r2r hold" "in2r hold" "r2out hold" "hold TNS" "f_max r2r" > "$SUM"
for c in ss tt ff; do
  ODB=$RES/6_final.odb SDC=$RES/6_final.sdc SPEF=$RES/6_final.spef LIB=${LIBS[$c]} CORNER=$c \
  OUT=$OUT/sta_$c.txt openroad -no_init -no_splash -exit scripts/sta_corners.tcl > "$OUT/sta_$c.log" 2>&1
  ws=$(grep -m1 "^worst slack max" "$OUT/sta_$c.txt" | awk '{print $NF}')
  wh=$(grep -m1 "^worst slack min" "$OUT/sta_$c.txt" | awk '{print $NF}')
  ts=$(grep -m1 "^tns max" "$OUT/sta_$c.txt" | awk '{print $NF}')
  th=$(grep -m1 "^tns min" "$OUT/sta_$c.txt" | awk '{print $NF}')
  g() { grep -m1 "^slack $1 $2" "$OUT/sta_$c.txt" | awk '{print $NF}'; }
  rs=$(g max reg2reg); rh=$(g min reg2reg); ih=$(g min in2reg); oh=$(g min reg2out)
  fmax=$(python3 -c "print(f'{1000/($period-($rs)):.1f}')")
  printf "%-6s %-14s %10s %10s %10s %10s %10s %10s %10s %11s\n" $c "${PVT[$c]}" $ws $ts $rs $rh $ih $oh $th $fmax >> "$SUM"
done
echo "clock period $period ns; slacks in ns; WNS/TNS: setup, all paths; r2r = reg-to-reg, in2r = input-to-reg, r2out = reg-to-output;" >> "$SUM"
echo "f_max r2r = 1 / (period - reg-to-reg setup WNS) in MHz (IO paths depend on the assumed 20 % IO delays)" >> "$SUM"
cat "$SUM"
