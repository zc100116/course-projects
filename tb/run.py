#!/usr/bin/env python3
"""Build and run a cocotb bench.

Usage (on the VM, normally through `make sim`):
    run.py <bench> [--sim icarus|verilator] [--waves] [--seed N] [--testcase NAME]

Each bench is declared in BENCHES below. Build products go to build/sim/<bench>/.
The FST waveform (if --waves) and wave_marks.json (time windows that the tests
flag as worth plotting) end up in the build directory as well.
"""
from __future__ import annotations

import argparse
import pathlib
import sys

from cocotb_tools.check_results import get_results
from cocotb_tools.runner import get_runner

ROOT = pathlib.Path(__file__).resolve().parents[1]

BENCHES = {
    "mac_ref": dict(
        top="mac_ref",
        sources=["rtl/ref/mac_ref.v"],
        test_module="test_mac_ref",
        params={"ACC_W": 32},
    ),
}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("bench", choices=sorted(BENCHES))
    ap.add_argument("--sim", default="icarus")
    ap.add_argument("--waves", action="store_true")
    ap.add_argument("--seed", type=int, default=12345)
    ap.add_argument("--testcase", default=None)
    args = ap.parse_args()

    cfg = BENCHES[args.bench]
    build_dir = ROOT / "build" / "sim" / args.bench
    runner = get_runner(args.sim)
    runner.build(
        sources=[ROOT / s for s in cfg["sources"]],
        hdl_toplevel=cfg["top"],
        parameters=cfg["params"],
        build_dir=build_dir,
        waves=args.waves,
        timescale=("1ns", "1ps"),
        always=True,
    )
    results = runner.test(
        hdl_toplevel=cfg["top"],
        test_module=cfg["test_module"],
        testcase=args.testcase,
        test_dir=ROOT / "tb",
        build_dir=build_dir,
        waves=args.waves,
        seed=args.seed,
        results_xml=str(build_dir / "results.xml"),
        extra_env={"REPO_ROOT": str(ROOT), "SIM_BUILD_DIR": str(build_dir),
                   "PYTHONPATH": f"{ROOT / 'model'}:{ROOT / 'tb'}"},
    )
    n_tests, n_fail = get_results(results)
    print(f"[run.py] bench={args.bench} sim={args.sim} tests={n_tests} failed={n_fail}")
    return 1 if n_fail else 0


if __name__ == "__main__":
    sys.exit(main())
