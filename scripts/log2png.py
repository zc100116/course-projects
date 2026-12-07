#!/usr/bin/env python3
"""Render (part of) a text log as a terminal-style PNG for the report.

    log2png.py LOG OUT.png [--title T] [--from REGEX] [--to REGEX] [--max-lines N]

The image header states the log file it was rendered from, so the figure is a
faithful rendering of real tool output, not a mock-up.
"""
from __future__ import annotations

import argparse
import re

from PIL import Image, ImageDraw, ImageFont

FONT = "/usr/share/fonts/dejavu-sans-mono-fonts/DejaVuSansMono.ttf"
FONT_B = "/usr/share/fonts/dejavu-sans-mono-fonts/DejaVuSansMono-Bold.ttf"
BG, FG, DIM, HL = (30, 30, 30), (220, 220, 220), (140, 140, 140), (120, 200, 120)
ERR = (240, 110, 110)
ANSI = re.compile(r"\x1b\[[0-9;]*m")


def pick(lines: list[str], start: str | None, stop: str | None, max_lines: int) -> list[str]:
    if start:
        idx = [i for i, l in enumerate(lines) if re.search(start, l)]
        if idx:
            lines = lines[idx[0]:]
    if stop:
        idx = [i for i, l in enumerate(lines) if re.search(stop, l)]
        if idx:
            lines = lines[: idx[-1] + 1]
    if len(lines) > max_lines:
        lines = ["... (%d earlier lines omitted)" % (len(lines) - max_lines)] + lines[-max_lines:]
    return lines


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("log")
    ap.add_argument("out")
    ap.add_argument("--title", default=None)
    ap.add_argument("--from", dest="start", default=None)
    ap.add_argument("--to", dest="stop", default=None)
    ap.add_argument("--max-lines", type=int, default=60)
    ap.add_argument("--width", type=int, default=150, help="wrap width in characters")
    a = ap.parse_args()

    raw = open(a.log, errors="replace").read().splitlines()
    raw = [ANSI.sub("", l).rstrip() for l in raw]
    body = []
    for l in pick(raw, a.start, a.stop, a.max_lines):
        body += [l[i:i + a.width] for i in range(0, max(len(l), 1), a.width)]

    font, bold, size = ImageFont.truetype(FONT, 15), ImageFont.truetype(FONT_B, 15), 15
    lh = int(size * 1.35)
    title = a.title or a.log
    header = [title, f"(rendered from log file: {a.log})"]
    cw = font.getlength("M")
    w = int(cw * min(a.width, max(len(x) for x in body + header)) + 40)
    h = lh * (len(body) + len(header) + 1) + 30
    img = Image.new("RGB", (w, h), BG)
    d = ImageDraw.Draw(img)
    y = 12
    d.text((20, y), header[0], font=bold, fill=HL); y += lh
    d.text((20, y), header[1], font=font, fill=DIM); y += lh * 2 - 6
    for l in body:
        col = ERR if re.search(r"\bERROR\b|FAIL=[1-9]|\sFAIL\s|mismatch: got", l) else FG
        if col == FG and re.search(r"\bPASS=\d+ FAIL=0\b|\bpassed\b", l):
            col = HL
        d.text((20, y), l, font=font, fill=col)
        y += lh
    img.save(a.out)
    print(f"[log2png] {a.out}  ({len(body)} lines)")


if __name__ == "__main__":
    main()
