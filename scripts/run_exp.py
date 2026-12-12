#!/usr/bin/env python3
"""PE-level design-space experiments E1-E3 (run on the VM through scripts/vm.sh).

    run_exp.py run    [--jobs 8] [--only NAME ...]   # RTL-to-GDS for every variant x clock target
    run_exp.py report                                # metrics table + figures from the evidence

Every variant goes through the full ORFS flow (synthesis, floorplan, placement, CTS,
routing, final reports) on nangate45 with the same flow settings; only the RTL
structure (or, for baseline B, the tool's own operator selection) differs.
Two clock targets per variant:
    1.5 ns : the spec target - compare area / power at the same frequency
    0.9 ns : aggressive      - compare the best reachable clock period
"""
from __future__ import annotations

import argparse
import concurrent.futures as cf
import csv
import json
import os
import pathlib
import subprocess
import time

from evidence_paths import implementation_dir

ROOT = pathlib.Path(__file__).resolve().parents[1]
TAG = "05_乘法器与加法器方案对比"
EVID = ROOT / "outputs" / "evidence" / TAG
CLOCKS = {"t1p5": 1.5, "t0p9": 0.9}

# name: (group, top, params, extra ORFS args, description)
VARIANTS = {
    # E1: multiplier only (registered in/out)
    "mul_A":     ("E1", "exp_mulr", "ARCH 0", "", "'*' default mapping"),
    "mul_B":     ("E1", "exp_mulr", "ARCH 0", "SWAP_ARITH_OPERATORS=1 OPENROAD_HIERARCHICAL=1", "'*' + tool operator selection"),
    "mul_C":     ("E1", "exp_mulr", "ARCH 1 CPA_ARCH 2", "", "hand Booth + Dadda + KS"),
    # E2: accumulation structure
    "mac_A":     ("E2", "exp_mac", "ARCH 0", "", "'*' and '+' default mapping"),
    "mac_B":     ("E2", "exp_mac", "ARCH 0", "SWAP_ARITH_OPERATORS=1 OPENROAD_HIERARCHICAL=1", "'*','+' + tool operator selection"),
    "mac_sep":   ("E2", "exp_mac", "ARCH 2 CPA_ARCH 2", "", "hand, multiply then add (2 CPAs)"),
    "mac_fused": ("E2", "exp_mac", "ARCH 1 CPA_ARCH 2", "", "hand, fused MAC (1 CPA)  [baseline]"),
    "mac_csa":   ("E2", "exp_mac", "ARCH 3 CPA_ARCH 2", "", "hand, carry-save acc (no CPA in loop)"),
    # E3: final adder of the fused MAC (Kogge-Stone is mac_fused)
    "cpa_rc":    ("E3", "exp_mac", "ARCH 1 CPA_ARCH 0", "", "fused MAC, ripple-carry"),
    "cpa_sk":    ("E3", "exp_mac", "ARCH 1 CPA_ARCH 1", "", "fused MAC, Sklansky"),
    "cpa_bk":    ("E3", "exp_mac", "ARCH 1 CPA_ARCH 3", "", "fused MAC, Brent-Kung"),
    "cpa_hc":    ("E3", "exp_mac", "ARCH 1 CPA_ARCH 4", "", "fused MAC, Han-Carlson"),
}


def run_one(name: str, ck: str) -> tuple[str, int, float]:
    _, top, params, extra, _ = VARIANTS[name]
    variant = f"{name}_{ck}"
    env = dict(os.environ, EXP_TOP=top, EXP_PARAMS=params, EXP_CLK=str(CLOCKS[ck]), LITE="1")
    args = f"NUM_CORES=2 {extra}".strip()
    cmd = ["make", "pnr", "DESIGN=exp", "PLATFORM=nangate45", f"VARIANT={variant}", f"TAG={TAG}",
           f"ORFS_ARGS={args}"]
    t0 = time.time()
    log = ROOT / "build" / "orfs" / f"run_{variant}.log"
    log.parent.mkdir(parents=True, exist_ok=True)
    with open(log, "w") as f:
        rc = subprocess.call(cmd, cwd=ROOT, env=env, stdout=f, stderr=subprocess.STDOUT)
    return variant, rc, time.time() - t0


def cmd_run(a) -> None:
    names = a.only or list(VARIANTS)
    jobs = [(n, ck) for n in names for ck in CLOCKS]
    print(f"[run_exp] {len(jobs)} runs, {a.jobs} in parallel")
    with cf.ThreadPoolExecutor(a.jobs) as ex:
        for variant, rc, dt in ex.map(lambda j: run_one(*j), jobs):
            print(f"[run_exp] {variant:18s} {'OK ' if rc == 0 else 'FAIL'} {dt / 60:5.1f} min", flush=True)


# ------------------------------------------------------------------ report
def metrics(variant: str) -> dict | None:
    d = EVID / implementation_dir("nangate45", "exp", variant)
    f = d / "运行日志" / "6_report.json"
    if not f.exists():
        return None
    r = json.loads(f.read_text())
    s = json.loads((d / "运行日志" / "1_synth.json").read_text()) if (d / "运行日志" / "1_synth.json").exists() else {}
    g = lambda k: r.get(k, float("nan"))
    clk = CLOCKS[variant.rsplit("_", 1)[1]]
    ws = g("finish__timing__setup__ws")
    return {
        "synth_area": s.get("synth__design__instance__area__stdcell", float("nan")),
        "area": g("finish__design__instance__area__stdcell"),
        "cells": g("finish__design__instance__count__stdcell"),
        "seq_area": g("finish__design__instance__area__class:sequential_cell"),
        "buf_area": g("finish__design__instance__area__class:timing_repair_buffer"),
        "clk": clk,
        "ws": ws,
        "tns": g("finish__timing__setup__tns"),
        "tmin": clk - ws,                         # smallest period the routed design supports
        "fmax_mhz": g("finish__timing__fmax") / 1e6,
        "power_mw": g("finish__power__total") * 1e3,
        "drc": _drc(d),
    }


def _drc(d: pathlib.Path) -> int:
    f = d / "分析报告" / "5_route_drc.rpt"
    return sum(1 for l in f.read_text().splitlines() if "violation type" in l.lower()) if f.exists() else -1


def cmd_report(_a) -> None:
    rows = []
    for name, (grp, top, params, extra, desc) in VARIANTS.items():
        for ck in CLOCKS:
            m = metrics(f"{name}_{ck}")
            if m:
                rows.append({"group": grp, "variant": name, "target": ck, "desc": desc, **m})
    with open(EVID / "results.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    md = ["# PE design-space experiments (nangate45, full ORFS flow, post-route)", "",
          "area = post-route standard-cell area (um^2); Tmin = clock period - WNS (ns); "
          "power = ORFS report_power at the target clock (default activity).", ""]
    for grp in ("E1", "E2", "E3"):
        md += [f"## {grp}", "",
               "| variant | description | area @1.5ns | power @1.5ns (mW) | WNS @1.5ns | area @0.9ns | Tmin @0.9ns | fmax (MHz) |",
               "|---|---|---|---|---|---|---|---|"]
        for name, v in VARIANTS.items():
            if v[0] != grp:
                continue
            m15 = next((r for r in rows if r["variant"] == name and r["target"] == "t1p5"), None)
            m09 = next((r for r in rows if r["variant"] == name and r["target"] == "t0p9"), None)
            f = lambda m, k, fmt: (fmt % m[k]) if m else "-"
            md.append(f"| {name} | {v[4]} | {f(m15, 'area', '%.0f')} | {f(m15, 'power_mw', '%.3f')} | "
                      f"{f(m15, 'ws', '%+.3f')} | {f(m09, 'area', '%.0f')} | {f(m09, 'tmin', '%.3f')} | "
                      f"{f(m09, 'fmax_mhz', '%.0f')} |")
        md.append("")
    (EVID / "results.md").write_text("\n".join(md))
    print("\n".join(md))
    plot(rows)


def plot(rows: list[dict]) -> None:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from matplotlib import font_manager
    for fam in ("Noto Sans CJK SC", "Sarasa UI SC", "Noto Sans CJK TC"):
        if any(fam == f.name for f in font_manager.fontManager.ttflist):
            plt.rcParams["font.family"] = fam
            break
    plt.rcParams["axes.unicode_minus"] = False
    label = {"mul_A": "A: '*' 默认", "mul_B": "B: '*' 工具择优", "mul_C": "C: 手工 Booth+Dadda",
             "mac_A": "A: 行为级", "mac_B": "B: 工具择优", "mac_sep": "先乘后加", "mac_fused": "融合 MAC",
             "mac_csa": "进位保留", "cpa_rc": "行波", "cpa_sk": "Sklansky", "mac_fused@E3": "Kogge-Stone",
             "cpa_bk": "Brent-Kung", "cpa_hc": "Han-Carlson"}
    groups = {"E1": ["mul_A", "mul_B", "mul_C"],
              "E2": ["mac_A", "mac_B", "mac_sep", "mac_fused", "mac_csa"],
              "E3": ["cpa_rc", "cpa_sk", "mac_fused", "cpa_bk", "cpa_hc"]}
    titles = {"E1": "E1 乘法器结构", "E2": "E2 累加结构", "E3": "E3 最终加法器（融合 MAC）"}
    for grp, names in groups.items():
        get = lambda n, ck, k: next((r[k] for r in rows if r["variant"] == n and r["target"] == ck), float("nan"))
        labels = [label.get(f"{n}@{grp}", label[n]) for n in names]
        fig, ax = plt.subplots(1, 2, figsize=(11, 4.2))
        x = range(len(names))
        ax[0].bar(x, [get(n, "t1p5", "area") for n in names], color="#4C78A8")
        ax[0].set_title(f"{titles[grp]}：面积（1.5 ns 约束，布线后）")
        ax[0].set_ylabel("标准单元面积 (µm²)")
        ax[1].bar(x, [get(n, "t0p9", "tmin") for n in names], color="#F58518")
        ax[1].set_title(f"{titles[grp]}：最小时钟周期（0.9 ns 约束）")
        ax[1].set_ylabel("Tmin = T − WNS (ns)")
        for a_ in ax:
            a_.set_xticks(list(x))
            a_.set_xticklabels(labels, rotation=20, ha="right")
            for p in a_.patches:
                a_.annotate(f"{p.get_height():.0f}" if p.get_height() > 10 else f"{p.get_height():.3f}",
                            (p.get_x() + p.get_width() / 2, p.get_height()), ha="center", va="bottom", fontsize=9)
        fig.tight_layout()
        fig.savefig(EVID / f"fig_{grp}.png", dpi=150)
        plt.close(fig)
    # area-delay scatter of everything at the aggressive target
    fig, ax = plt.subplots(figsize=(7, 5))
    for r in rows:
        if r["target"] != "t0p9":
            continue
        ax.scatter(r["tmin"], r["area"], s=40)
        ax.annotate(label[r["variant"]] if r["variant"] != "mac_fused" else "融合 MAC (KS)",
                    (r["tmin"], r["area"]), fontsize=8, xytext=(4, 3), textcoords="offset points")
    ax.set_xlabel("最小时钟周期 Tmin (ns)")
    ax.set_ylabel("布线后面积 (µm²)")
    ax.set_title("各方案面积-延迟分布（0.9 ns 约束）")
    ax.grid(alpha=0.3)
    fig.tight_layout()
    fig.savefig(EVID / "fig_area_delay.png", dpi=150)
    print(f"[run_exp] figures in {EVID}")


def main() -> None:
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    r = sub.add_parser("run")
    r.add_argument("--jobs", type=int, default=8)
    r.add_argument("--only", nargs="*")
    sub.add_parser("report")
    a = ap.parse_args()
    {"run": cmd_run, "report": cmd_report}[a.cmd](a)


if __name__ == "__main__":
    main()
