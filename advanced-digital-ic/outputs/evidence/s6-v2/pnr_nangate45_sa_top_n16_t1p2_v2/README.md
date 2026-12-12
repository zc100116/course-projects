# ORFS run: nangate45 / sa_top / n16_t1p2_v2

Collected 2026-12-08 20:38 from `/home/userone/sa_proj/build/orfs` on xunipc.

- `reports/`  ORFS stage reports (synthesis stats, floorplan, placement, CTS, routing, final timing/power/area)
- `logs/`     per-step tool logs
- `results/`  Final Verilog netlist and SDC. The full DEF, GDS and SPEF remain on the simulation VM.
- `../layout_jpg/`  Selected layout views. The 16×16 filenames start with `v2_n16_`.
- `../formal/`  Independent RTL comparisons with clock gates folded into enables. For the separate ORFS checks, see `logs/4_rsz_lec_check.log` and `logs/6_final_lec_check.log`.
