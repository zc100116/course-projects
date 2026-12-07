#!/usr/bin/env python3
"""Take real GTKWave screenshots of the windows listed in wave_marks.json.

    wave2png.py BUILD_DIR OUT_DIR [--top TOP]

BUILD_DIR holds <top>.fst and wave_marks.json (written by the cocotb tests).
GTKWave runs on a private Xvfb display; ImageMagick `import` grabs the window.
Signal entries may carry a display format suffix: name:hex | name:dec | name:sdec | name:bin
"""
from __future__ import annotations

import argparse
import json
import os
import pathlib
import subprocess
import tempfile
import time

FMT = {"hex": "Hex", "dec": "Decimal", "sdec": "Signed_Decimal", "bin": "Binary"}


TCL_HELPERS = r"""
proc fullname {base} {
    set n [gtkwave::getNumFacs]
    set pre "${base}\["
    for {set i 0} {$i < $n} {incr i} {
        set f [gtkwave::getFacName $i]
        if {$f eq $base || [string first $pre $f] == 0} { return $f }
    }
    return $base
}
"""


def tcl_for(top: str, mark: dict) -> str:
    """Tcl that adds the signals, applies display formats and zooms to the window."""
    sigs, fmts = [], {}
    for s in mark["signals"]:
        name, _, fmt = s.partition(":")
        sigs.append(f"{top}.{name}")
        if fmt:
            fmts.setdefault(FMT[fmt], []).append(f"{top}.{name}")
    t0 = int(mark["t0_ns"] * 1000)  # dump timescale is 1 ps
    t1 = int(mark["t1_ns"] * 1000)
    lines = [TCL_HELPERS,
             f"gtkwave::/Edit/Set_Trace_Max_Hier {mark.get('hier', 1)}",
             f"set sigs {{}}; foreach s {{{' '.join(sigs)}}} {{ lappend sigs [fullname $s] }}",
             "gtkwave::addSignalsFromList $sigs"]
    for fmt, lst in fmts.items():
        lines += ["gtkwave::/Edit/UnHighlight_All",
                  f"set h {{}}; foreach s {{{' '.join(lst)}}} {{ lappend h [fullname $s] }}",
                  "gtkwave::highlightSignalsFromList $h",
                  f"gtkwave::/Edit/Data_Format/{fmt}"]
    lines += ["gtkwave::/Edit/UnHighlight_All",
              f"gtkwave::setZoomRangeTimes {t0} {t1}"]
    return "\n".join(lines) + "\n"


def find_window(disp: int) -> str | None:
    tree = subprocess.run(["xwininfo", "-display", f":{disp}", "-root", "-tree"],
                          capture_output=True, text=True).stdout
    for line in tree.splitlines():
        if '"GTKWave - ' in line:
            return line.split()[0]
    return None


def shoot(fst: pathlib.Path, tcl: str, out: pathlib.Path, disp: int, size=(1700, 900)) -> None:
    xvfb = subprocess.Popen(["Xvfb", f":{disp}", "-screen", "0", f"{size[0] + 100}x{size[1] + 150}x24",
                             "-nolisten", "tcp"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    # GTK must use the X11 backend under Xvfb, otherwise the main window is never mapped
    env = dict(os.environ, DISPLAY=f":{disp}", GDK_BACKEND="x11")
    with tempfile.TemporaryDirectory() as td:
        script = pathlib.Path(td) / "view.tcl"
        script.write_text(tcl)
        rc = pathlib.Path(td) / "gtkwaverc"
        rc.write_text(f"initial_window_x {size[0]}\ninitial_window_y {size[1]}\nsplash_disable 1\n")
        time.sleep(1.0)
        gw = subprocess.Popen(["gtkwave", "--rcfile", str(rc), "-S", str(script), str(fst)],
                              env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            wid = None
            for _ in range(40):                      # wait up to 20 s for the main window
                time.sleep(0.5)
                wid = find_window(disp)
                if wid:
                    break
            if not wid:
                raise RuntimeError("GTKWave main window did not appear")
            time.sleep(3.0)                          # let the Tcl script finish drawing
            subprocess.run(["import", "-display", f":{disp}", "-window", wid, str(out)], check=True)
        finally:
            gw.terminate(); gw.wait(timeout=10)
            xvfb.terminate(); xvfb.wait(timeout=10)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("build_dir", type=pathlib.Path)
    ap.add_argument("out_dir", type=pathlib.Path)
    ap.add_argument("--top", default=None)
    a = ap.parse_args()
    marks = json.loads((a.build_dir / "wave_marks.json").read_text())
    fsts = sorted(a.build_dir.glob("*.fst"))
    top = a.top or fsts[0].stem
    fst = a.build_dir / f"{top}.fst"
    a.out_dir.mkdir(parents=True, exist_ok=True)
    for i, (name, mark) in enumerate(marks.items()):
        out = a.out_dir / f"wave_{name}.png"
        shoot(fst, tcl_for(top, mark), out, disp=90 + i,
              size=(mark.get("width", 1700), 200 + 24 * len(mark["signals"])))
        (a.out_dir / f"wave_{name}.txt").write_text(
            f"GTKWave screenshot of {fst.name}, {mark['t0_ns']:.0f}-{mark['t1_ns']:.0f} ns\n{mark.get('note','')}\n")
        print(f"[wave2png] {out}")


if __name__ == "__main__":
    main()
