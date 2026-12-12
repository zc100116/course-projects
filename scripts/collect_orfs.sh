#!/usr/bin/env bash
# Archive the evidence of one ORFS run into an evidence folder.
#   collect_orfs.sh WORK PLATFORM DESIGN VARIANT OUTDIR
set -euo pipefail
WORK=$1 PLAT=$2 DES=$3 VAR=$4 OUT=$5
ROOT=$(cd "$(dirname "$0")/.." && pwd)
PLOTPY="env PYTHONPATH=$ROOT/.pylib /opt/eda-open/python-env-20261204/bin/python3"
R=$WORK/reports/$PLAT/$DES/$VAR
L=$WORK/logs/$PLAT/$DES/$VAR
S=$WORK/results/$PLAT/$DES/$VAR
mkdir -p "$OUT"/{分析报告,运行日志,版图与报告截图,最终设计文件}

cp -f "$R"/*.rpt "$R"/*.txt "$R"/*.json "$OUT/分析报告/" 2>/dev/null || true
cp -f "$L"/*.log "$L"/*.json "$OUT/运行日志/" 2>/dev/null || true
cp -f "$S"/6_final.v "$S"/6_final.sdc "$S"/6_final.gds "$S"/6_final.def "$S"/6_final.spef "$OUT/最终设计文件/" 2>/dev/null || true
# LITE=1 (design-space experiments): keep only the overall layout and the worst path image
for w in "$R"/*.webp; do
  [ -e "$w" ] || continue
  b=$(basename "${w%.webp}")
  if [ "${LITE:-0}" = 1 ] && [ "$b" != final_all ] && [ "$b" != final_worst_path ]; then continue; fi
  convert "$w" "$OUT/版图与报告截图/$b.png"
done
if [ "${LITE:-0}" = 1 ]; then
  rm -f "$OUT"/最终设计文件/6_final.def "$OUT"/最终设计文件/6_final.spef "$OUT"/最终设计文件/6_final.gds
fi

# KLayout rendering of the final GDS with the platform layer colours
LYP=$(ls /opt/eda-open/current/flow/platforms/$PLAT/*.lyp 2>/dev/null | head -1 || true)
if [ -f "$S/6_final.gds" ] && [ "${LITE:-0}" != 1 ]; then
  klayout -zz -r "$ROOT/scripts/gds2png.py" -rd gds="$S/6_final.gds" -rd lyp="$LYP" \
          -rd out="$OUT/版图与报告截图/klayout_6_final_gds.png" >/dev/null
fi

# terminal-style renderings of the key text reports
F=$OUT/分析报告/6_finish.rpt
if [ -f "$F" ]; then
  $PLOTPY "$ROOT/scripts/log2png.py" "$F" "$OUT/版图与报告截图/report_finish_summary.png" \
      --title "ORFS final report: $PLAT/$DES/$VAR (6_finish.rpt)" --max-lines 70 >/dev/null
fi
[ -f "$OUT/分析报告/synth_stat.txt" ] && $PLOTPY "$ROOT/scripts/log2png.py" "$OUT/分析报告/synth_stat.txt" \
      "$OUT/版图与报告截图/report_synth_stat.png" --title "Yosys synthesis statistics: $PLAT/$DES/$VAR" --max-lines 70 >/dev/null

cat > "$OUT/README.md" <<MD
# ORFS run: $PLAT / $DES / $VAR

Collected $(date '+%Y-%m-%d %H:%M') from \`$WORK\` on $(hostname).

- \`分析报告/\`  ORFS stage reports (synthesis stats, floorplan, placement, CTS, routing, final timing/power/area)
- \`运行日志/\`     per-step tool logs
- \`最终设计文件/\`  final netlist, SDC, DEF, GDS (and SPEF)
- \`版图与报告截图/\`   layout images saved by OpenROAD (final_*.png, cts_*.png), KLayout render of the GDS,
                and renderings of the text reports
MD
echo "[collect_orfs] $OUT"
