#!/usr/bin/env python3
"""Architecture figures of the report, drawn as SVG (vector, self-contained).

    draw_figs.py OUT_DIR

fig_arch.svg   (a) array: skewed operand streams, N x N PE grid, result chain, controller;
               (b) zoom into one PE
fig_pe.svg     PE micro-architecture with the post-route critical path
fig_dadda.svg  dot diagram of the fused-MAC Dadda tree (heights from gen_stats.json)
fig_chain.svg  space-time diagram of the result chain (no collision at gap 2N-1)

Style follows IEEE architecture papers: serif bold labels, flat fills with black outlines,
gray dashed panels labelled (a)/(b), dark module blocks, thick block arrows, legend on top.
"""
from __future__ import annotations

import json
import math
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
FONT = "'Times New Roman', Times, 'Liberation Serif', 'Nimbus Roman', 'Noto Serif CJK SC', serif"

# ---------------------------------------------------------------------- palette
INK = "#000000"
PANEL_F, PANEL_S = "#ececec", "#555555"       # gray dashed panels
MOD_F = "#7f7f7f"                              # dark module blocks (white text)
ARRAY_F = "#a9d8f0"                            # PE-array backing
A_CELL, B_CELL = "#aab0ef", "#c5e0a5"          # operand elements
REG_F = "#fbe4a6"                              # registers, highlighted PE
SH_F = "#f3c79a"                               # result register
C_OP = "#9eaac0"                               # operand path (thick gray)
C_R = "#e8893a"                                # result chain (orange)
C_CTL = "#2b3a55"                              # control path (navy, dashed)
C_CP = "#d32f2f"                               # critical path
C_A = "#4b5bd0"                                # series colours (chain / dadda)


class Svg:
    def __init__(self, w: int, h: int):
        self.w, self.h = w, h
        self.el: list[str] = []
        self.markers: dict[str, tuple[str, float]] = {}

    def add(self, s: str) -> None:
        self.el.append(s)

    def rect(self, x, y, w, h, fill="#fff", stroke=INK, sw=1.5, rx=0, dash=None):
        d = f' stroke-dasharray="{dash}"' if dash else ""
        self.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" '
                 f'stroke="{stroke}" stroke-width="{sw}"{d}/>')

    def text(self, x, y, s, size=14, anchor="middle", color=INK, weight="normal", italic=False, rot=None):
        st = ' font-style="italic"' if italic else ""
        tr = f' transform="rotate({rot} {x} {y})"' if rot is not None else ""
        self.add(f'<text x="{x}" y="{y}" font-size="{size}" text-anchor="{anchor}" fill="{color}" '
                 f'font-weight="{weight}"{st}{tr} dominant-baseline="middle">{s}</text>')

    def line(self, pts, color=INK, sw=1.8, arrow=True, dash=None, head=None):
        pts = [tuple(p) for p in pts]
        mk = ""
        if arrow:
            h = head or max(10.0, 3.0 * sw)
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
def sub(base: str, idx: str, size=14) -> str:
    return f'{base}<tspan baseline-shift="sub" font-size="{size * 0.7:.1f}">{idx}</tspan>'


def panel(s, x, y, w, h, tag):
    s.rect(x, y, w, h, fill=PANEL_F, stroke=PANEL_S, sw=1.6, rx=12, dash="8,5")
    s.text(x + 14, y + 22, tag, size=18, weight="bold", anchor="start")


def module(s, x, y, w, h, t1, t2="", size=16):
    """dark module block with white text (Allocator / Encoder style)"""
    s.rect(x, y, w, h, fill=MOD_F, stroke=INK, sw=1.4, rx=3)
    if t2:
        s.text(x + w / 2, y + h / 2 - 9, t1, size=size, weight="bold", color="#fff")
        s.text(x + w / 2, y + h / 2 + 11, t2, size=size - 3, color="#fff")
    else:
        s.text(x + w / 2, y + h / 2, t1, size=size, weight="bold", color="#fff")


def reg(s, x, y, w, h, t, fill=REG_F, size=15):
    """register: flat box with clock wedge"""
    s.rect(x, y, w, h, fill=fill, stroke=INK, sw=1.6)
    s.add(f'<polyline points="{x},{y + h - 10} {x + 7},{y + h - 5} {x},{y + h}" fill="none" '
          f'stroke="{INK}" stroke-width="1.3"/>')
    s.text(x + w / 2, y + h / 2, t, size=size, weight="bold")


def mux(s, x, y, h, label=""):
    s.add(f'<polygon points="{x},{y} {x + 24},{y + 10} {x + 24},{y + h - 10} {x},{y + h}" fill="#ffffff" '
          f'stroke="{INK}" stroke-width="1.5"/>')
    if label:
        s.text(x + 12, y + h + 14, label, size=13)


def hbrace(s, x1, x2, y, h=12):
    m = (x1 + x2) / 2
    s.add(f'<path d="M{x1},{y} Q{x1},{y + h / 2} {x1 + h},{y + h / 2} L{m - h},{y + h / 2} '
          f'Q{m},{y + h / 2} {m},{y + h} Q{m},{y + h / 2} {m + h},{y + h / 2} L{x2 - h},{y + h / 2} '
          f'Q{x2},{y + h / 2} {x2},{y}" fill="none" stroke="{INK}" stroke-width="1.5"/>')


def pill(s, x, y, t, color):
    w = 10 + 7.4 * len(t)
    s.add(f'<rect x="{x - w / 2}" y="{y - 11}" width="{w}" height="22" rx="4" fill="#fff" '
          f'stroke="{color}" stroke-width="1.6"/>')
    s.text(x, y + 1, t, size=14, color=color, weight="bold")


def legend(s, y, items):
    """items: (kind, x, label); kind = ('arrow', color, sw, dash) | ('cell', fill)"""
    for kind, x, label in items:
        if kind[0] == "arrow":
            _, c, sw, d = kind
            s.line([(x, y), (x + 56, y)], c, sw=sw, dash=d, head=max(12, 3 * sw))
            s.text(x + 66, y + 1, label, size=17, weight="bold", anchor="start")
        else:
            s.rect(x, y - 10, 20, 20, fill=kind[1], stroke=INK, sw=1.4)
            s.text(x + 28, y + 1, label, size=17, weight="bold", anchor="start")


# ---------------------------------------------------------------------- array (+ PE zoom)
def fig_arch(out: pathlib.Path) -> None:
    s = Svg(1500, 910)
    legend(s, 26, [(("arrow", C_OP, 5, None), 30, "Operand Path"),
                   (("arrow", C_R, 3.5, None), 270, "Result Chain"),
                   (("arrow", C_CTL, 2, "6,4"), 500, "Control Path"),
                   (("cell", A_CELL), 740, "A Element"),
                   (("cell", B_CELL), 900, "B Element"),
                   (("cell", "#ffffff"), 1060, "Skew Slot (1-cycle delay)")])

    n, K = 4, 4                                  # drawn array size and tile depth
    P, G = 70, 104                               # PE size and pitch
    X0, Y0 = 470, 410                            # PE(0,0)
    C, CG = 26, 30                               # element cell size and pitch
    px = lambda j: X0 + j * G
    py = lambda i: Y0 + i * G
    AY, BX, RX = 35, 22, 54                      # a lane (y), b lane (x), result lane (x) inside a PE pitch

    panel(s, 20, 62, 960, 836, "(a)")
    s.text(36, 874, "Systolic Array", size=24, weight="bold", anchor="start")

    # ---------------- output ports (top)
    s.rect(px(0) - 10, 110, (n - 1) * G + P + 20, 38, fill=REG_F, stroke=INK, sw=1.6)
    s.text(px(0) + ((n - 1) * G + P) / 2, 130, "Output Ports: out_data[j], out_valid[j]", size=17,
           weight="bold")

    # ---------------- B elements (top), column j skewed by j cycles
    for j in range(n):
        x = px(j) + BX - C / 2
        for q in range(j + K):
            y = Y0 - 30 - (q + 1) * CG
            if q < j:
                s.rect(x, y, C, C, fill="#ffffff", stroke=INK, sw=1.3)
            else:
                s.rect(x, y, C, C, fill=B_CELL, stroke=INK, sw=1.3)
                s.text(x + C / 2, y + C / 2, sub("b", f"{q - j}{j}", 15), size=15)
        s.line([(px(j) + BX, Y0 - 32), (px(j) + BX, Y0)], C_OP, sw=5, head=14)
        s.line([(px(j) + RX, Y0), (px(j) + RX, 148)], C_R, sw=3.5)
    s.text(px(0) - 22, 250, "B Tile (K×N)", size=18, weight="bold", anchor="end")
    s.text(px(0) - 22, 274, "column j skewed by j cycles", size=15, anchor="end")

    # ---------------- A elements (left), row i skewed by i cycles
    for i in range(n):
        y = py(i) + AY - C / 2
        for q in range(i + K):
            x = X0 - 30 - (q + 1) * CG
            if q < i:
                s.rect(x, y, C, C, fill="#ffffff", stroke=INK, sw=1.3)
            else:
                s.rect(x, y, C, C, fill=A_CELL, stroke=INK, sw=1.3)
                s.text(x + C / 2, y + C / 2, sub("a", f"{i}{q - i}", 15), size=15)
        s.line([(X0 - 32, py(i) + AY), (X0, py(i) + AY)], C_OP, sw=5, head=14)
    xl = X0 - 30 - (n - 1 + K) * CG                # left end of the last row
    hbrace(s, xl, xl + K * CG - 4, py(n - 1) + AY + C / 2 + 6)
    s.text(xl + (K * CG - 4) / 2, py(n - 1) + AY + 46, "K beats", size=15)
    s.text(xl, 826, "A Tile (N×K)", size=18, weight="bold", anchor="start")
    s.text(xl, 850, "row i skewed by i cycles", size=15, anchor="start")

    # ---------------- PE array
    s.rect(X0 - 22, Y0 - 22, (n - 1) * G + P + 50, (n - 1) * G + P + 50, fill=ARRAY_F, stroke=INK, sw=1.6)
    for i in range(n):
        for j in range(n):
            x, y = px(j), py(i)
            hl = (i, j) == (1, n - 1)
            s.rect(x, y, P, P, fill=REG_F if hl else "#ffffff", stroke=INK, sw=2.2 if hl else 1.8)
            s.text(x + P / 2, y + P / 2, sub("PE", f"{i}{j}", 20), size=20, weight="bold")
            if j < n - 1:
                s.line([(x + P, y + AY), (px(j + 1), y + AY)], C_OP, sw=5, head=14)
            if i < n - 1:
                s.line([(x + BX, y + P), (x + BX, py(i + 1))], C_OP, sw=5, head=14)
                s.line([(x + RX, py(i + 1)), (x + RX, y + P)], C_R, sw=3.5)
        s.line([(px(n - 1) + P, py(i) + AY), (px(n - 1) + P + 24, py(i) + AY)], C_OP, sw=5, head=14)
        s.line([(px(i) + BX, py(n - 1) + P), (px(i) + BX, py(n - 1) + P + 24)], C_OP, sw=5, head=14)
    s.text(X0 + ((n - 1) * G + P) / 2, 846, "N×N PE Array (4×4 shown; N = 8, 16 implemented)",
           size=17, weight="bold")

    # ---------------- tile controller
    module(s, 44, 100, 250, 52, "Tile Controller", size=18)
    s.rect(44, 152, 250, 52, fill="#ffffff", stroke=INK, sw=1.4)
    s.text(169, 168, "in_ready = ¬(in_valid ∧ in_last", size=15)
    s.text(169, 188, "∧ gap &lt; 2N−1)", size=15)
    s.line([(270, 204), (270, 372), (X0 - 12, 372), (X0 - 12, py(0) + AY - 4)], C_CTL, sw=2, dash="6,4")
    s.text(280, 360, "v, l: travel with a", size=15, anchor="start", color=C_CTL, weight="bold")

    # ---------------- (b) PE zoom
    bx, by, bw, bh = 1000, 62, 480, 836
    hx, hy = px(n - 1) + P, py(1)
    for (x1, y1), (x2, y2) in (((hx, hy), (bx, by + 40)), ((hx, hy + P), (bx, by + bh - 40))):
        s.add(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{INK}" stroke-width="1.2" '
              f'stroke-dasharray="5,4"/>')
    panel(s, bx, by, bw, bh, "(b)")
    s.text(1195, 874, "Processing Element", size=24, weight="bold")

    LB, LA, LS, LO = 1050, 1100, 1340, 1450       # lanes: b_out, a->PP, sh_in, sh_out
    # operands
    s.line([(1180, 40), (1180, 100)], C_OP, sw=5, head=14)
    s.text(1190, 80, "b_in", size=15, weight="bold", anchor="start")
    reg(s, 1150, 100, 60, 30, "b_q")
    s.line([(1150, 115), (LB, 115), (LB, 898)], C_OP, sw=5, head=14)
    s.text(LB + 8, 846, "b_out", size=15, weight="bold", anchor="start")
    s.line([(986, 175), (1080, 175)], C_OP, sw=5, head=14)
    s.text(1004, 158, "a_in", size=15, weight="bold", anchor="start")
    reg(s, 1080, 160, 60, 30, "a_q")
    s.line([(1140, 175), (1494, 175)], C_OP, sw=5, head=14)
    s.text(1440, 158, "a_out", size=15, weight="bold", anchor="end")
    # arithmetic stack
    MX, MW = 1140, 240
    s.line([(1180, 130), (1180, 212)], INK, sw=2)
    module(s, MX, 212, MW, 50, "Booth Encoder", "radix-4, 5 digits")
    s.line([(LA, 190), (LA, 319), (MX, 319)], INK, sw=2)
    s.line([(1260, 262), (1260, 294)], INK, sw=2)
    module(s, MX, 294, MW, 50, "Partial Products", "5 × 10 b + neg bits")
    s.line([(1260, 344), (1260, 376)], INK, sw=2)
    module(s, MX, 376, MW, 76, "")
    s.text(1260, 396, "Dadda Tree", size=16, weight="bold", color="#fff")
    s.text(1260, 418, "7 rows → 2, 4 levels", size=13, color="#fff")
    s.text(1260, 436, "41 FA + 27 HA", size=13, color="#fff")
    s.line([(1080, 414), (MX, 414)], INK, sw=2)
    s.text(1078, 400, "const", size=14, anchor="start")
    s.line([(1220, 452), (1220, 484)], INK, sw=2)
    s.line([(1300, 452), (1300, 484)], INK, sw=2)
    module(s, MX, 484, MW, 50, "Sklansky CPA", "32 b, 5 prefix levels")
    reg(s, 1200, 570, 180, 36, "acc (32 b)")
    s.line([(1290, 534), (1290, 570)], INK, sw=2)
    s.line([(1380, 588), (1420, 588), (1420, 414), (1380, 414)], INK, sw=2)
    s.line([(1170, 534), (1170, 654)], INK, sw=2)
    s.text(1162, 556, "sum", size=14, anchor="end")
    reg(s, MX, 654, MW, 36, "sh (33 b)", fill=SH_F)
    # result chain
    s.line([(LS, 898), (LS, 690)], C_R, sw=3.5)
    s.text(LS + 8, 846, "sh_in", size=15, weight="bold", anchor="start")
    s.line([(1380, 672), (LO, 672), (LO, 40)], C_R, sw=3.5)
    s.text(LO - 8, 120, "sh_out", size=15, weight="bold", anchor="end")
    s.text(1066, 730, "acc ← v ? (l ? 0 : sum) : acc", size=15, anchor="start", italic=True)
    s.text(1066, 754, "sh ← (v ∧ l) ? sum : sh_in", size=15, anchor="start", italic=True)
    s.text(1066, 788, "85 flip-flops per PE", size=15, anchor="start")
    s.save(out / "fig_arch.svg")


# ---------------------------------------------------------------------- PE (detailed, with critical path)
def fig_pe(out: pathlib.Path) -> None:
    s = Svg(1330, 620)
    legend(s, 24, [(("arrow", C_OP, 5, None), 30, "Operand Path"),
                   (("arrow", INK, 2, None), 270, "Datapath"),
                   (("arrow", C_R, 3.5, None), 470, "Result Chain"),
                   (("arrow", C_CTL, 2, "6,4"), 710, "Control"),
                   (("arrow", C_CP, 3.5, "9,4"), 900, "Critical Path")])
    s.add('<g transform="translate(0,56)">')

    def blk(x, y, w, h, t1, t2=""):
        s.rect(x, y, w, h, fill=MOD_F, stroke=INK, sw=1.4, rx=3)
        s.text(x + w / 2, y + 22, t1, size=16, weight="bold", color="#fff")
        if t2:
            s.text(x + w / 2, y + 42, t2, size=13, color="#fff")

    def r(x, y, w, t):
        reg(s, x, y, w, 28, t, size=14)

    s.rect(60, 50, 1080, 460, fill=PANEL_F, stroke=PANEL_S, sw=1.6, rx=12, dash="8,5")
    s.text(76, 72, "PE(i, j)", size=20, weight="bold", anchor="start")

    # lanes: a (y=112), v/l (y=150) left -> right; b top -> bottom
    s.text(16, 94, "a_in", size=15, weight="bold", anchor="start")
    r(92, 98, 48, "a_q")
    s.line([(16, 112), (92, 112)], C_OP, sw=5, head=14)
    s.line([(140, 112), (1186, 112)], C_OP, sw=5, head=14)
    s.text(1190, 112, "a_out", size=15, weight="bold", anchor="start")
    s.text(16, 131, "v_in, l_in", size=15, weight="bold", anchor="start")
    r(92, 136, 48, "v, l")
    s.line([(16, 150), (92, 150)], C_OP, sw=5, head=14)
    s.line([(140, 150), (1186, 150)], C_OP, sw=5, head=14)
    s.text(1190, 150, "v_out, l_out", size=15, weight="bold", anchor="start")
    s.text(242, 8, "b_in", size=15, weight="bold", anchor="start")
    r(208, 186, 48, "b_q")
    s.line([(232, -4), (232, 186)], C_OP, sw=5, head=14)
    s.line([(208, 200), (180, 200), (180, 552)], C_OP, sw=5, head=14)
    s.text(188, 548, "b_out", size=15, weight="bold", anchor="start")

    # datapath row
    blk(208, 250, 120, 72, "Booth Enc.", "radix-4, 5 groups")
    s.line([(244, 214), (244, 250)], sw=2)
    blk(360, 250, 120, 72, "PP Select", "5 × 10 b + neg")
    s.line([(328, 282), (360, 282)], sw=2)
    s.line([(120, 126), (120, 230), (420, 230), (420, 250)], sw=2)
    blk(512, 236, 150, 100, "Dadda Tree", "7 → 2 rows, 4 levels")
    s.text(587, 300, "41 FA + 27 HA", size=13, color="#fff")
    s.line([(480, 282), (512, 282)], sw=2)
    s.text(587, 204, "const −Σ2^(9+2g)", size=13)
    s.line([(587, 214), (587, 236)], sw=2)
    blk(694, 250, 130, 72, "Sklansky CPA", "32 b, 5 levels")
    s.line([(662, 268), (694, 268)], sw=2)
    s.line([(662, 296), (694, 296)], sw=2)
    s.text(678, 258, "S", size=13)
    s.text(678, 308, "C", size=13)
    mux(s, 862, 248, 68, "l_q ? 0 : sum")
    s.line([(824, 282), (862, 282)], sw=2)
    s.text(843, 272, "sum", size=13)
    s.text(850, 258, "0", size=13)
    s.line([(856, 258), (862, 258)], arrow=False, sw=1.5)
    mux(s, 926, 248, 68, "en = v_q")
    s.line([(886, 282), (926, 282)], sw=2)
    r(984, 268, 56, "acc")
    s.line([(950, 282), (984, 282)], sw=2)
    s.text(1012, 256, "32 b", size=13)
    s.line([(1040, 282), (1064, 282), (1064, 372), (630, 372), (630, 336)], sw=2)
    s.text(830, 386, "accumulator = one row of the tree (fused MAC)", size=13)
    # controls from the v/l lane
    s.line([(874, 150), (874, 252)], C_CTL, sw=1.8, dash="5,4")
    s.line([(938, 150), (938, 252)], C_CTL, sw=1.8, dash="5,4")
    # result chain
    s.line([(843, 282), (843, 440), (862, 440)], sw=2)
    mux(s, 862, 410, 68, "load = v_q ∧ l_q")
    s.line([(886, 444), (984, 444)], sw=2)
    r(984, 430, 56, "sh")
    s.line([(1040, 444), (1100, 444), (1100, 6)], C_R, sw=3.5)
    s.text(1108, 16, "sh_out, sh_v_out → PE(i−1, j)", size=15, weight="bold", anchor="start")
    s.line([(760, 552), (760, 468), (862, 468)], C_R, sw=3.5)
    s.text(768, 548, "sh_in, sh_v_in ← PE(i+1, j)", size=15, weight="bold", anchor="start")

    # critical path overlay (white halo keeps it readable on the dark blocks)
    cp = [(214, 214), (214, 312), (360, 312), (512, 312), (662, 312), (694, 312), (824, 312),
          (850, 312), (850, 296), (984, 290)]
    s.line(cp, "#ffffff", sw=7, arrow=False)
    s.line(cp, C_CP, sw=3.5, dash="9,4", head=16)
    pill(s, 344, 346, "Booth + PP 0.21 ns", C_CP)
    pill(s, 556, 358, "Dadda 0.37 ns", C_CP)
    pill(s, 759, 346, "CPA 0.35 ns", C_CP)
    pill(s, 1000, 226, "select 0.09 ns", C_CP)
    s.text(76, 474, "Critical path (post-route, 8×8):", size=15, color=C_CP, weight="bold", anchor="start")
    s.text(76, 494, "b_q → … → acc, 1.02 ns of logic", size=15, color=C_CP, anchor="start")
    s.add("</g>")
    s.save(out / "fig_pe.svg")


# ---------------------------------------------------------------------- Dadda
def fig_dadda(out: pathlib.Path) -> None:
    st = json.loads((ROOT / "outputs/evidence/s2-pe/gen_stats.json").read_text())["trees"]["sa_tree_mac"]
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
    N = 8
    tmax = 40
    dx, dy = 15, 24
    W = tmax * dx
    s = Svg(2 * (W + 90) + 40, N * dy + 150)
    for p, gap in enumerate((2 * N - 1, 2 * N - 2)):
        ox, oy = 60 + p * (W + 110), 50
        s.text(ox + W / 2, 22, f"({'ab'[p]})  gap between tile ends = {gap}"
               + ("  (= 2N−1, no collision)" if p == 0 else "  (even, ≤ 2N−2: collision)"),
               size=13, weight="bold", color="#111")
        for i in range(N):
            s.text(ox - 10, oy + i * dy, f"row {i}", size=10, anchor="end", color="#555")
            s.line([(ox, oy + i * dy), (ox + W, oy + i * dy)], "#e3e3e3", sw=0.8, arrow=False)
        for t in range(0, tmax + 1, 5):
            s.text(ox + t * dx, oy + N * dy + 2, str(t), size=10, color="#555")
            s.line([(ox + t * dx, oy - 6), (ox + t * dx, oy + (N - 1) * dy + 6)], "#f0f0f0", sw=0.8,
                   arrow=False)
        s.text(ox + W / 2, oy + N * dy + 22, "cycles after the last beat of tile 1 (column 0)", size=11,
               color="#555")
        occ: dict[tuple[int, int], int] = {}
        for tile, L, col in ((1, 0, C_A), (2, gap, C_R)):
            for i in range(N):
                pts = []
                for m in range(i + 1):               # loaded at row i, t = L+2+i; moves up 1 row/cycle
                    t, row = L + 2 + i + m, i - m
                    pts.append((ox + t * dx, oy + row * dy))
                    occ.setdefault((t, row), 0)
                    occ[(t, row)] += 1
                if len(pts) > 1:
                    s.line(pts, col, sw=1.8, arrow=False)
                for x, y in pts:
                    s.add(f'<circle cx="{x}" cy="{y}" r="3.2" fill="{col}"/>')
                x, y = pts[-1]
                s.line([(x, y - 2), (x, y - 14)], col, sw=1.4, head=7)
        for (t, row), n in occ.items():
            if n > 1:
                x, y = ox + t * dx, oy + row * dy
                s.add(f'<circle cx="{x}" cy="{y}" r="8" fill="none" stroke="{C_CP}" stroke-width="2.2"/>')
    lx, ly = 60, N * dy + 128
    s.line([(lx, ly), (lx + 30, ly)], C_A, arrow=False)
    s.text(lx + 36, ly, "tile 1 results R_i", size=11.5, anchor="start")
    s.line([(lx + 200, ly), (lx + 230, ly)], C_R, arrow=False)
    s.text(lx + 236, ly, "tile 2 results", size=11.5, anchor="start")
    s.add(f'<circle cx="{lx + 400}" cy="{ly}" r="7" fill="none" stroke="{C_CP}" stroke-width="2.2"/>')
    s.text(lx + 414, ly, "two results in one register (collision)", size=11.5, anchor="start")
    s.text(lx + 700, ly, "R_i: loaded into row i, moves up one row per cycle, leaves at row 0 (↑)",
           size=11.5, anchor="start", color="#444")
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
