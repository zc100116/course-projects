#!/usr/bin/env python3
"""Architecture figures of the report, drawn as SVG (vector, self-contained).

    draw_figs.py OUT_DIR

fig_arch.svg   (a) array: skew registers, N x N PE grid, result chain, controller; (b) one PE
fig_pe.svg     PE micro-architecture with the post-route critical path
fig_dadda.svg  dot diagram of the fused-MAC Dadda tree (heights from gen_stats.json)
fig_chain.svg  space-time diagram of the result chain (no collision at gap 2N-1)

Style follows DAC accelerator papers (Gemmini, SALO, Oltron): sans-serif labels, small filled
PE squares on a pastel array backing, registers with clock wedges, buffers as bars with rotated
text, dashed chip boundary, thin coloured arrows per operand, legend box, sub-captions below.
"""
from __future__ import annotations

import json
import math
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
FONT = "Calibri, Carlito, 'Segoe UI', 'Liberation Sans', Arial, 'Noto Sans CJK SC', sans-serif"

# ---------------------------------------------------------------------- palette (Office pastel)
INK = "#000000"
ARR_BG = "#dae3f3"                 # PE-array backing
PE_F = "#8faadc"                   # PE squares
HL_F = "#e07a7a"                   # highlighted PE
HL_BG = "#f4d3d3"
BUF_F = "#c5e0b4"                  # interface bars
OUT_F = "#ffe699"                  # output interface
CTL_F = "#f8cbad"                  # controller
BLK_F = "#deebf7"                  # arithmetic blocks
TREE_F = "#e2f0d9"
C_A = "#2f5597"                    # a (blue)
C_B = "#548235"                    # b (green)
C_R = "#c55a11"                    # result chain (orange)
C_CTL = "#7030a0"                  # control (purple, dashed)
C_CP = "#d32f2f"                   # critical path
C_GRAY = "#7f7f7f"


class Svg:
    def __init__(self, w: int, h: int):
        self.w, self.h = w, h
        self.el: list[str] = []
        self.markers: dict[str, tuple[str, float]] = {}

    def add(self, s: str) -> None:
        self.el.append(s)

    def rect(self, x, y, w, h, fill="#fff", stroke=INK, sw=1.2, rx=0, dash=None):
        d = f' stroke-dasharray="{dash}"' if dash else ""
        self.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" '
                 f'stroke="{stroke}" stroke-width="{sw}"{d}/>')

    def text(self, x, y, s, size=15, anchor="middle", color=INK, weight="normal", italic=False, rot=None):
        st = ' font-style="italic"' if italic else ""
        tr = f' transform="rotate({rot} {x} {y})"' if rot is not None else ""
        if rot is None:
            y = y + size * 0.35            # vertical centring without dominant-baseline (renderer-independent)
        else:
            x = x + size * 0.35
        self.add(f'<text x="{x:.1f}" y="{y:.1f}" font-size="{size}" text-anchor="{anchor}" fill="{color}" '
                 f'font-weight="{weight}"{st}{tr}>{s}</text>')

    def line(self, pts, color=INK, sw=1.4, arrow=True, dash=None, head=None):
        pts = [tuple(p) for p in pts]
        mk = ""
        if arrow:
            h = head or max(9.0, 3.5 * sw)
            (x1, y1), (x2, y2) = pts[-2], pts[-1]
            L = math.hypot(x2 - x1, y2 - y1)
            k = min(0.7 * h, 0.9 * L) / L
            pts[-1] = (x2 - (x2 - x1) * k, y2 - (y2 - y1) * k)
            mid = f"ah-{color[1:]}-{int(h)}"
            self.markers[mid] = (color, h)
            mk = f' marker-end="url(#{mid})"'
        d = " ".join(f"{x:.1f},{y:.1f}" for x, y in pts)
        ds = f' stroke-dasharray="{dash}"' if dash else ""
        self.add(f'<polyline points="{d}" fill="none" stroke="{color}" stroke-width="{sw}" '
                 f'stroke-linejoin="round"{mk}{ds}/>')

    def dot(self, x, y, color=INK, r=3):
        self.add(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}"/>')

    def save(self, path: pathlib.Path) -> None:
        defs = "".join(
            f'<marker id="{mid}" markerUnits="userSpaceOnUse" viewBox="0 0 10 10" refX="3" refY="5" '
            f'markerWidth="{h}" markerHeight="{h}" orient="auto"><path d="M0,0 L10,5 L0,10 z" '
            f'fill="{c}"/></marker>' for mid, (c, h) in self.markers.items())
        body = "\n".join(self.el)
        path.write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w} {self.h}" width="{self.w}" '
            f'height="{self.h}" font-family="{FONT}"><defs>{defs}</defs>'
            f'<rect width="100%" height="100%" fill="#ffffff"/>\n{body}\n</svg>\n', encoding="utf-8")


# ---------------------------------------------------------------------- helpers
def sub(base: str, idx: str, size=15) -> str:
    return f'{base}<tspan baseline-shift="sub" font-size="{size * 0.7:.1f}">{idx}</tspan>'


def reg(s, x, y, w, h, t="", fill="#ffffff", size=14, vertical=False):
    """register: box with clock wedge on the bottom-left (or left-bottom when vertical)"""
    s.rect(x, y, w, h, fill=fill, stroke=INK, sw=1.2)
    if vertical:
        s.add(f'<polyline points="{x},{y + h} {x + 6},{y + h - 8} {x + 12},{y + h}" fill="none" '
              f'stroke="{INK}" stroke-width="1"/>')
    else:
        s.add(f'<polyline points="{x},{y + h - 9} {x + 6},{y + h - 4.5} {x},{y + h}" fill="none" '
              f'stroke="{INK}" stroke-width="1"/>')
    if t:
        cx, cy = x + w / 2, y + h / 2
        s.text(cx, cy, t, size=size, rot=-90 if vertical else None)


def block(s, x, y, w, h, t1, t2="", fill=BLK_F, size=15):
    s.rect(x, y, w, h, fill=fill, stroke=INK, sw=1.2)
    if t2:
        s.text(x + w / 2, y + h / 2 - 9, t1, size=size, weight="bold")
        s.text(x + w / 2, y + h / 2 + 10, t2, size=size - 2)
    else:
        s.text(x + w / 2, y + h / 2, t1, size=size, weight="bold")


def bar(s, x, y, w, h, t, fill, size=15):
    """buffer / interface bar, text rotated when tall"""
    s.rect(x, y, w, h, fill=fill, stroke=INK, sw=1.2)
    s.text(x + w / 2, y + h / 2, t, size=size, rot=-90 if h > w else None)


def op(s, x, y, sym, r=15):
    """operator circle (multiply / add)"""
    s.add(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#ffffff" stroke="{INK}" stroke-width="1.2"/>')
    s.text(x, y + 1, sym, size=20)


def mux(s, x, y, h, label=""):
    s.add(f'<polygon points="{x},{y} {x + 22},{y + 9} {x + 22},{y + h - 9} {x},{y + h}" fill="#ffffff" '
          f'stroke="{INK}" stroke-width="1.2"/>')
    if label:
        s.text(x + 11, y + h + 13, label, size=13)


def icg(s, x, y, xr, en, lab_left=False):
    """clock gate attached to the register whose left edge is at xr (same row, height 26)"""
    s.rect(x, y + 3, 32, 20, fill="#e7e6e6", stroke=INK, sw=1.1)
    s.text(x + 16, y + 13, "ICG", size=11, weight="bold")
    s.line([(x + 32, y + 13), (xr, y + 13)], INK, sw=1.1, head=7)
    if lab_left:
        s.text(x - 4, y + 13, en, size=12, anchor="end", color=C_CTL)
    else:
        s.text(x + 16, y - 6, en, size=12, color=C_CTL)


def pe_icg(s, x, y, y_reg, en):
    """clock gate below a register: box at (x, y), gated clock up into the register at y_reg"""
    s.rect(x, y, 34, 20, fill="#e7e6e6", stroke=INK, sw=1.1)
    s.text(x + 17, y + 10, "ICG", size=11, weight="bold")
    s.line([(x + 17, y), (x + 17, y_reg)], INK, sw=1.1, head=7)
    s.text(x + 40, y + 10, en, size=13, anchor="start", color=C_CTL)


def pill(s, x, y, t, color):
    w = 10 + 7.6 * len(t)
    s.add(f'<rect x="{x - w / 2}" y="{y - 11}" width="{w}" height="22" rx="3" fill="#fff" '
          f'stroke="{color}" stroke-width="1.4"/>')
    s.text(x, y, t, size=14, color=color, weight="bold")


def legend_box(s, x, y, items, cols=1, colw=230, rowh=24):
    """SALO-style legend box. items: (kind, payload, label)"""
    rows = math.ceil(len(items) / cols)
    s.rect(x, y, cols * colw + 16, rows * rowh + 12, fill="#ffffff", stroke=INK, sw=1)
    for k, (kind, pay, label) in enumerate(items):
        cx = x + 10 + (k // rows) * colw
        cy = y + 6 + (k % rows) * rowh + rowh / 2
        if kind == "arrow":
            c, dash = pay
            s.line([(cx, cy), (cx + 34, cy)], c, sw=1.8, dash=dash, head=10)
        elif kind == "sq":
            s.rect(cx + 8, cy - 8, 16, 16, fill=pay, stroke=INK, sw=1)
        elif kind == "reg":
            reg(s, cx + 4, cy - 9, 26, 18)
        s.text(cx + 44, cy, label, size=14, anchor="start")


# ---------------------------------------------------------------------- array (+ PE)
def fig_arch(out: pathlib.Path) -> None:
    s = Svg(1420, 810)
    n = 4
    P, G = 54, 88                                # PE square and pitch
    X0, Y0 = 440, 310                            # PE(0,0)
    px = lambda j: X0 + j * G
    py = lambda i: Y0 + i * G
    AY, BX, RX = 18, 18, 40                      # a lane (y), b lane (x), result lane (x) within a PE
    RW, RH = 20, 16                              # skew register size
    XE, YE = px(n - 1) + P, py(n - 1) + P        # array extents

    # ---------------- chip boundary
    s.rect(150, 48, 720, 652, fill="none", stroke=INK, sw=1.2, dash="7,5")
    s.text(160, 64, "sa_top", size=14, anchor="start", italic=True)

    # ---------------- PE array backing + PEs
    s.rect(X0 - 22, Y0 - 22, XE - X0 + 44, YE - Y0 + 44, fill=ARR_BG, stroke="none", rx=10)
    hi, hj = 1, n - 1
    for i in range(n):
        for j in range(n):
            x, y = px(j), py(i)
            hl = (i, j) == (hi, hj)
            s.rect(x, y, P, P, fill=HL_F if hl else PE_F, stroke=INK, sw=1.2)
            s.text(x + P / 2 - 4, y + P / 2 + 4, sub("PE", f"{i}{j}", 15), size=15)
            if j < n - 1:
                s.line([(x + P, y + AY), (px(j + 1), y + AY)], C_A)
            if i < n - 1:
                s.line([(x + BX, y + P), (x + BX, py(i + 1))], C_B)
                s.line([(x + RX, py(i + 1)), (x + RX, y + P)], C_R)
        s.line([(XE, py(i) + AY), (XE + 18, py(i) + AY)], C_A)
        s.line([(px(i) + BX, YE), (px(i) + BX, YE + 18)], C_B)
        s.text(px(i) + RX, YE + 12, "0", size=13, color=C_R)
        s.line([(px(i) + RX, YE + 4), (px(i) + RX, YE)], C_R, arrow=False)

    # ---------------- B: ports and column skew registers (column j: j stages)
    for j in range(n):
        x = px(j) + BX
        s.text(x, 30, sub("b", str(j), 15), size=15, color=C_B)
        ys = [236 - k * 30 for k in range(j)][::-1]       # register tops, top -> bottom
        prev = 40
        for yt in ys:
            s.line([(x, prev), (x, yt)], C_B)
            reg(s, x - RW / 2, yt, RW, RH)
            prev = yt + RH
        s.line([(x, prev), (x, Y0)], C_B)
    s.text(px(0) - 30, 214, "column skew", size=14, anchor="end")
    s.text(px(0) - 30, 232, "(j stages for column j)", size=14, anchor="end")

    # ---------------- A: ports and row skew registers (row i: i stages, carries v, l)
    for i in range(n):
        y = py(i) + AY
        s.text(108, y, sub("a", str(i), 15), size=15, color=C_A, anchor="end")
        xs = [X0 - 56 - k * 36 for k in range(i)][::-1]
        prev = 118
        for xl in xs:
            s.line([(prev, y), (xl, y)], C_A)
            reg(s, xl, y - RH / 2, RW, RH)
            prev = xl + RW
        s.line([(prev, y), (X0, y)], C_A)
    s.text(X0 - 110, YE + 34, "row skew (i stages for row i;", size=14)
    s.text(X0 - 110, YE + 52, "v, l travel with a)", size=14)

    # ---------------- result bus -> output interface
    BUSY = 272
    for j in range(n):
        x = px(j) + RX
        s.line([(x, Y0), (x, BUSY)], C_R, arrow=False)
        s.dot(x, BUSY, C_R, 2.6)
    OX = XE + 44
    s.line([(px(0) + RX, BUSY), (OX, BUSY)], C_R)
    s.text(OX - 26, BUSY - 13, "N×33 b", size=13, color=C_R)
    bar(s, OX, 252, 30, YE - 252 + 22, "Output Interface", OUT_F)
    s.line([(OX + 30, 470), (898, 470)], C_R)
    s.text(878, 452, "out_data", size=14, anchor="start")
    s.text(878, 490, "out_valid", size=14, anchor="start")

    # ---------------- controller
    block(s, 176, 84, 170, 58, "Tile Controller", "refuse even d ≤ 2N−2", fill=CTL_F)
    s.line([(40, 100), (176, 100)])
    s.text(40, 86, "in_valid, in_last", size=14, anchor="start")
    s.line([(176, 128), (40, 128)])
    s.text(40, 142, "in_ready", size=14, anchor="start")
    s.line([(200, 142), (200, py(0) + AY)], C_CTL, dash="5,4")
    s.text(206, 262, "v, l", size=14, color=C_CTL, anchor="start")

    # ---------------- legend + caption (a)
    legend_box(s, 150, 712, [("arrow", (C_A, None), "a (9 b), v, l"),
                             ("arrow", (C_B, None), "b (9 b)"),
                             ("arrow", (C_R, None), "result chain sh (33 b)"),
                             ("arrow", (C_CTL, "5,4"), "control"),
                             ("reg", None, "skew register"),
                             ("sq", PE_F, "PE (fused INT8 MAC)")], cols=3, colw=240)
    s.text(510, 790, "(a) N×N output-stationary systolic array (4×4 shown)", size=16, weight="bold")

    # ---------------- (b) PE
    bx0, by0, bx1, by1 = 990, 150, 1380, 680
    hx, hy = px(hj) + P, py(hi)
    for (x1, y1), (x2, y2) in (((hx, hy), (bx0, by0)), ((hx, hy + P), (bx0, by1))):
        s.add(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{C_GRAY}" stroke-width="1.6" '
              f'stroke-dasharray="6,4"/>')
    s.rect(bx0, by0, bx1 - bx0, by1 - by0, fill=HL_BG, stroke=INK, sw=1.2)
    # b: port, register, pass-through to the lower PE
    s.line([(1190, 110), (1190, 176)], C_B)
    s.text(1198, 140, "from upper PE (b)", size=14, anchor="start", color=C_B)
    reg(s, 1140, 176, 100, 24, "b_q (9 b)")
    s.line([(1140, 188), (1050, 188), (1050, 720)], C_B)
    s.text(1058, 708, "to lower PE (b)", size=14, anchor="start", color=C_B)
    # a: port, register, pass-through to the right PE
    s.line([(950, 250), (1006, 250)], C_A)
    s.text(948, 234, "a, v, l", size=14, anchor="start", color=C_A)
    reg(s, 1006, 226, 26, 110, "a_q, v, l", vertical=True)
    s.line([(1032, 250), (1420, 250)], C_A)
    s.text(1340, 266, "to right PE", size=14, anchor="end", color=C_A)
    # fused MAC
    s.rect(1080, 286, 250, 222, fill="none", stroke=INK, sw=1, dash="4,3")
    s.text(1088, 300, "fused MAC", size=13, anchor="start", italic=True)
    s.line([(1190, 200), (1190, 316)])
    block(s, 1130, 316, 120, 30, "Booth enc.", size=14)
    s.line([(1190, 346), (1190, 365)])
    op(s, 1190, 380, "×")
    s.line([(1019, 336), (1019, 380), (1175, 380)], C_A)
    s.text(1214, 380, "5 PP", size=13, anchor="start")
    s.line([(1190, 395), (1190, 414)])
    s.add(f'<polygon points="1120,414 1260,414 1230,450 1150,450" fill="{TREE_F}" stroke="{INK}" '
          f'stroke-width="1.2"/>')
    s.text(1190, 432, "Dadda 7:2", size=14, weight="bold")
    s.line([(1190, 450), (1190, 466)])
    block(s, 1140, 466, 100, 28, "Sklansky", size=14)
    s.line([(1190, 494), (1190, 540)])
    s.text(1198, 520, "sum", size=13, anchor="start")
    reg(s, 1190, 540, 90, 26, "acc (32 b)", size=13)
    icg(s, 1150, 540, 1190, "v")
    s.line([(1280, 553), (1310, 553), (1310, 432), (1244, 432)])
    s.line([(1190, 508), (1140, 508), (1140, 604)])
    s.dot(1190, 508)
    reg(s, 1130, 604, 150, 26, "sh (33 b)", fill=OUT_F, size=13)
    icg(s, 1090, 604, 1130, "sh_en")
    # result chain
    s.line([(1250, 720), (1250, 630)], C_R)
    s.text(1258, 708, "from lower PE (sh)", size=14, anchor="start", color=C_R)
    s.line([(1280, 617), (1350, 617), (1350, 110)], C_R)
    s.text(1342, 102, "to upper PE (sh)", size=14, anchor="end", color=C_R)
    s.text(1185, 790, "(b) Processing element", size=16, weight="bold")
    s.save(out / "fig_arch.svg")


# ---------------------------------------------------------------------- PE (detailed, with critical path)
def fig_pe(out: pathlib.Path) -> None:
    s = Svg(1330, 650)

    def blk(x, y, w, h, t1, t2="", fill=BLK_F):
        s.rect(x, y, w, h, fill=fill, stroke=INK, sw=1.2)
        s.text(x + w / 2, y + 22, t1, size=16, weight="bold")
        if t2:
            s.text(x + w / 2, y + 44, t2, size=13)

    def r(x, y, w, t, fill="#ffffff"):
        reg(s, x, y, w, 28, t, fill=fill, size=14)

    s.rect(60, 50, 1080, 460, fill="#f5f8fc", stroke=INK, sw=1.2)
    s.text(76, 70, "PE(i, j)", size=18, weight="bold", anchor="start")

    # lanes: a (y=112), v/l (y=150) left -> right; b top -> bottom
    s.text(16, 96, "a_in", size=15, anchor="start", color=C_A)
    r(92, 98, 48, "a_q")
    s.line([(16, 112), (92, 112)], C_A, sw=1.8)
    s.line([(140, 112), (1186, 112)], C_A, sw=1.8)
    s.text(1190, 112, "a_out", size=15, anchor="start", color=C_A)
    s.text(16, 134, "v_in, l_in", size=15, anchor="start", color=C_A)
    r(92, 136, 48, "v, l")
    s.line([(16, 150), (92, 150)], C_A, sw=1.8)
    s.line([(140, 150), (1186, 150)], C_A, sw=1.8)
    s.text(1190, 150, "v_out, l_out", size=15, anchor="start", color=C_A)
    s.text(242, 18, "b_in", size=15, anchor="start", color=C_B)
    r(208, 186, 48, "b_q")
    s.line([(232, 8), (232, 186)], C_B, sw=1.8)
    s.line([(208, 200), (180, 200), (180, 562)], C_B, sw=1.8)
    s.text(188, 556, "b_out", size=15, anchor="start", color=C_B)

    # datapath row
    blk(208, 250, 120, 72, "Booth enc.", "radix-4, 5 groups")
    s.line([(244, 214), (244, 250)])
    blk(360, 250, 120, 72, "PP select", "5 × 10 b + neg")
    s.line([(328, 282), (360, 282)])
    s.line([(120, 126), (120, 230), (420, 230), (420, 250)], C_A, sw=1.8)
    s.add(f'<polygon points="512,236 662,236 640,336 534,336" fill="{TREE_F}" stroke="{INK}" '
          f'stroke-width="1.2"/>')
    s.text(587, 258, "Dadda tree", size=16, weight="bold")
    s.text(587, 280, "7 → 2 rows, 4 levels", size=13)
    s.text(587, 298, "41 FA + 27 HA", size=13)
    s.line([(480, 282), (518, 282)])
    s.text(587, 204, "const −Σ2^(9+2g)", size=13)
    s.line([(587, 214), (587, 236)])
    blk(694, 250, 130, 72, "Sklansky CPA", "32 b, 5 levels")
    s.line([(652, 268), (694, 268)])
    s.line([(646, 296), (694, 296)])
    s.text(676, 258, "S", size=13)
    s.text(676, 308, "C", size=13)
    mux(s, 862, 248, 68, "clr = l_q")
    s.line([(824, 282), (862, 282)])
    s.text(843, 272, "sum", size=13)
    s.text(850, 258, "0", size=13)
    s.line([(856, 258), (862, 258)], arrow=False)
    r(984, 268, 56, "acc")
    s.line([(884, 282), (984, 282)])
    pe_icg(s, 996, 318, 296, "v_q")
    s.text(1012, 256, "32 b", size=13)
    s.line([(1040, 282), (1064, 282), (1064, 372), (600, 372), (600, 336)])
    s.text(830, 386, "accumulator = one row of the tree (fused MAC)", size=13)
    # controls from the v/l lane
    s.line([(874, 150), (874, 252)], C_CTL, dash="5,4")
    # result chain
    s.line([(843, 282), (843, 440), (862, 440)])
    s.dot(843, 282)
    mux(s, 862, 410, 68, "load = v_q ∧ l_q")
    s.line([(884, 444), (984, 444)])
    r(984, 430, 56, "sh", fill=OUT_F)
    pe_icg(s, 996, 480, 458, "sh_en")
    s.line([(1040, 444), (1100, 444), (1100, 6)], C_R, sw=1.8)
    s.text(1108, 16, "sh_out, sh_v_out → PE(i−1, j)", size=15, anchor="start", color=C_R)
    s.line([(760, 562), (760, 468), (862, 468)], C_R, sw=1.8)
    s.text(768, 556, "sh_in, sh_v_in ← PE(i+1, j)", size=15, anchor="start", color=C_R)

    # critical path overlay (v2, post-route 8x8, TT): b_q -> Booth/PP -> Dadda -> CPA -> load select -> sh
    cp = [(214, 214), (214, 312), (360, 312), (512, 312), (662, 312), (694, 312), (824, 312),
          (834, 312), (834, 456), (862, 456)]
    s.line(cp, C_CP, sw=3, dash="9,4", arrow=False)
    s.line([(886, 452), (984, 452)], C_CP, sw=3, dash="9,4", head=14)
    pill(s, 344, 346, "Booth + PP 0.19 ns", C_CP)
    pill(s, 540, 356, "Dadda 0.40 ns", C_CP)
    pill(s, 759, 346, "CPA 0.43 ns", C_CP)
    pill(s, 936, 412, "select 0.03 ns", C_CP)
    s.text(76, 474, "critical path (post-route, 8×8, TT):", size=15, color=C_CP, weight="bold", anchor="start")
    s.text(76, 494, "b_q → … → sh, 1.04 ns of logic", size=15, color=C_CP, anchor="start")

    legend_box(s, 300, 590, [("arrow", (C_A, None), "a, v, l"), ("arrow", (C_B, None), "b"),
                             ("arrow", (INK, None), "datapath"), ("arrow", (C_R, None), "result chain"),
                             ("arrow", (C_CTL, "5,4"), "control"), ("arrow", (C_CP, "9,4"), "critical path")],
               cols=6, colw=128)
    s.save(out / "fig_pe.svg")


# ---------------------------------------------------------------------- Dadda
def fig_dadda(out: pathlib.Path) -> None:
    st = json.loads((ROOT / "outputs/evidence/06_运算单元生成与穷举验证/gen_stats.json").read_text())["trees"]["sa_tree_mac"]
    H = st["heights"]
    cols = len(H[0])
    dx, dy, r = 22, 11, 4
    panel = 7 * dy + 30
    s = Svg(80 + cols * dx + 160, 40 + len(H) * panel + 40)
    labels = ["dot matrix (5 PP + neg + acc + const)"] + [f"after level {k}" for k in range(1, len(H))]
    for k, h in enumerate(H):
        y0 = 40 + k * panel
        base = y0 + 7 * dy + 4
        mh = max(h)
        s.text(60 + cols * dx + 20, y0 + 7 * dy / 2 + 4, f"max {mh}", size=12, anchor="start",
               color=C_A if k == 0 else "#333", weight="bold")
        s.text(70, y0 + 2, labels[k], size=12, anchor="start", color="#333")
        for c in range(cols):
            x = 60 + (cols - 1 - c) * dx + dx / 2     # bit 31 on the left
            for d in range(h[c]):
                s.add(f'<circle cx="{x}" cy="{base - d * dy}" r="{r}" fill="#1d2b4a"/>')
        s.line([(60, base + 8), (60 + cols * dx, base + 8)], "#bbbbbb", sw=0.8, arrow=False)
    for c in range(0, cols, 4):
        x = 60 + (cols - 1 - c) * dx + dx / 2
        s.text(x, 40 + len(H) * panel + 6, str(c), size=10, color="#555")
    s.text(60 + cols * dx / 2, 40 + len(H) * panel + 26, "column (bit weight)", size=11, color="#555")
    s.text(60 + cols * dx + 20, 22, f"{st['fa']} FA + {st['ha']} HA", size=12, anchor="start",
           color="#333")
    s.save(out / "fig_dadda.svg")


# ---------------------------------------------------------------------- result chain
def fig_chain(out: pathlib.Path) -> None:
    """Space-time diagram of one column of the result chain for two tiles whose last
    beats are `gap` cycles apart: in order (gap = 2N-1), interleaved (odd gap), collision
    (even gap <= 2N-2)."""
    N = 8
    tmax = 34
    dx, dy = 23, 19
    W = tmax * dx
    PH = N * dy + 78                                   # panel pitch
    cases = [(2 * N - 1, "(a) d = 15 = 2N−1: tile 2 starts after tile 1 has left, outputs in tile order"),
             (9, "(b) d = 9 (odd): the two tiles interleave on alternate cycles, no collision"),
             (2 * N - 2, "(c) d = 14 (even, ≤ 2N−2): collision, the controller refuses this end time")]
    s = Svg(W + 130, len(cases) * PH + 60)
    for p, (gap, title) in enumerate(cases):
        ox, oy = 70, 50 + p * PH
        s.text(ox - 50, oy - 28, title, size=15, weight="bold", anchor="start")
        for i in range(N):
            s.text(ox - 10, oy + i * dy, f"row {i}", size=12, anchor="end", color="#555")
            s.line([(ox, oy + i * dy), (ox + W, oy + i * dy)], "#e3e3e3", sw=0.8, arrow=False)
        for t in range(0, tmax + 1, 2):
            s.line([(ox + t * dx, oy - 6), (ox + t * dx, oy + (N - 1) * dy + 6)], "#f2f2f2", sw=0.8,
                   arrow=False)
            if t % 4 == 0:
                s.text(ox + t * dx, oy + N * dy - 2, str(t), size=12, color="#555")
        occ: dict[tuple[int, int], int] = {}
        for L, col in ((0, C_A), (gap, C_R)):
            for i in range(N):
                pts = []
                for m in range(i + 1):               # loaded at row i, t = L+2+i; moves up 1 row/cycle
                    t, row = L + 2 + i + m, i - m
                    pts.append((ox + t * dx, oy + row * dy))
                    occ[(t, row)] = occ.get((t, row), 0) + 1
                if len(pts) > 1:
                    s.line(pts, col, sw=1.8, arrow=False)
                for x, y in pts:
                    s.dot(x, y, col, 3.2)
                x, y = pts[-1]
                s.line([(x, y - 2), (x, y - 13)], col, sw=1.4, head=7)
        for (t, row), n in occ.items():
            if n > 1:
                x, y = ox + t * dx, oy + row * dy
                s.add(f'<circle cx="{x}" cy="{y}" r="8" fill="none" stroke="{C_CP}" stroke-width="2.2"/>')
    s.text(70 + W / 2, len(cases) * PH + 8, "cycles after the last beat of tile 1 (column 0)", size=13,
           color="#555")
    lx, ly = 20, len(cases) * PH + 40
    s.line([(lx, ly), (lx + 30, ly)], C_A, arrow=False)
    s.text(lx + 36, ly, "tile 1 results", size=13, anchor="start")
    s.line([(lx + 160, ly), (lx + 190, ly)], C_R, arrow=False)
    s.text(lx + 196, ly, "tile 2 results", size=13, anchor="start")
    s.add(f'<circle cx="{lx + 330}" cy="{ly}" r="7" fill="none" stroke="{C_CP}" stroke-width="2.2"/>')
    s.text(lx + 344, ly, "collision", size=13, anchor="start")
    s.text(lx + 440, ly, "row i: loaded at t_L+2+i, leaves row 0 (↑) at t_L+2+2i",
           size=13, anchor="start", color="#444")
    s.save(out / "fig_chain.svg")


def main() -> None:
    out = pathlib.Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    fig_arch(out)
    fig_pe(out)
    fig_dadda(out)
    fig_chain(out)
    print(f"[draw_figs] {out}: fig_arch.svg fig_pe.svg fig_dadda.svg fig_chain.svg")


if __name__ == "__main__":
    main()
