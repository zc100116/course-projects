"""Small helpers shared by the cocotb benches."""
from __future__ import annotations

import json
import os
import pathlib
import sys

from cocotb.utils import get_sim_time

ROOT = pathlib.Path(os.environ.get("REPO_ROOT", pathlib.Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(ROOT / "model"))

MODES = [(False, False), (False, True), (True, False), (True, True)]


def mode_name(a_signed: bool, b_signed: bool) -> str:
    return ("S" if a_signed else "U") + ("S" if b_signed else "U")


class WaveMarks:
    """Record [t0, t1] windows (ns) that are worth turning into waveform figures."""

    def __init__(self) -> None:
        self.path = pathlib.Path(os.environ.get("SIM_BUILD_DIR", ".")) / "wave_marks.json"

    def add(self, name: str, t0: float, t1: float, signals: list[str], note: str = "", hier: int = 1,
            width: int = 1700) -> None:
        """hier  = how many trailing hierarchy levels GTKWave shows in the signal names
        width = window width in pixels (choose it so that every cycle is wide enough
                for the longest value shown)."""
        marks = json.loads(self.path.read_text()) if self.path.exists() else {}
        marks[name] = {"t0_ns": t0, "t1_ns": t1, "signals": signals, "note": note, "hier": hier,
                       "width": width}
        self.path.write_text(json.dumps(marks, indent=2, ensure_ascii=False))


def now_ns() -> float:
    return get_sim_time("ns")
