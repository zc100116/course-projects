#!/usr/bin/env python3
"""Architecture figures of the report, drawn as SVG (vector, self-contained).

    draw_figs.py OUT_DIR

fig_arch.svg   array architecture: input skew banks, N x N PE grid, dataflow, controller
fig_pe.svg     PE micro-architecture with the post-route critical path
fig_dadda.svg  dot diagram of the fused-MAC Dadda tree (heights from gen_stats.json)
fig_chain.svg  space-time diagram of the result chain (no collision at gap 2N-1)
"""
from __future__ import annotations

import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
FONT = "Helvetica, Arial, 'Noto Sans CJK SC', sans-serif"
C_A, C_B, C_R, C_CTL, C_CP = "#1f5fae", "#2e8b3e", "#d9711c", "#666666", "#c62828"
PE_FILL, REG_FILL, BLK_FILL = "#eef3fb", "#fff6d6", "#f4f4f4"


class Svg:
    def __init__(self, w: int, h: int):
        self.w, self.h = w, h
        self.el: list[str] = []
        self.colors: set[str] = {"#222222"}

    def add(self, s: str) -> None:
        self.el.append(s)

    def rect(self, x, y, w, h, fill="#fff", stroke="#222", sw=1.2, rx=0, dash=None):
        d = f' stroke-dasharray="{dash}"' if dash else ""
        self.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" '
                 f'stroke="{stroke}" stroke-width="{sw}"{d}/>')

    def text(self, x, y, s, size=13, anchor="middle", color="#111", weight="normal", italic=False):
        st = ' font-style="italic"' if italic else ""
        self.add(f'<text x="{x}" y="{y}" font-size="{size}" text-anchor="{anchor}" fill="{color}" '
                 f'font-weight="{weight}"{st} dominant-baseline="middle">{s}</text>')

    def line(self, pts, color="#222", sw=1.6, arrow=True, dash=None):
        d = " ".join(f"{x},{y}" for x, y in pts)
        self.colors.add(color)
        mk = f' marker-end="url(#ah-{color[1:]})"' if arrow else ""
        ds = f' stroke-dasharray="{dash}"' if dash else ""
        self.add(f'<polyline points="{d}" fill="none" stroke="{color}" stroke-width="{sw}"{mk}{ds}/>')

    def reg(self, x, y, w=22, h=22, label=""):
        """flip-flop symbol: box with clock triangle"""
        self.rect(x, y, w, h, fill=REG_FILL, stroke="#555", sw=1)
        self.add(f'<polyline points="{x},{y + h - 7} {x + 5},{y + h - 3.5} {x},{y + h}" fill="none" '
                 f'stroke="#555" stroke-width="0.9"/>')
        if label:
            self.text(x + w / 2, y + h / 2 - 1, label, size=9)

    def save(self, path: pathlib.Path) -> None:
        colors = self.colors
        defs = SHADOW + "".join(
            f'<marker id="ah-{c[1:]}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" '
            f'markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="{c}"/></marker>'
            for c in colors)
        body = "\n".join(self.el)
        path.write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w} {self.h}" width="{self.w}" '
            f'height="{self.h}" font-family="{FONT}"><defs>{defs}</defs>'
            f'<rect width="100%" height="100%" fill="#ffffff"/>\n{body}\n</svg>\n', encoding="utf-8")


# ---------------------------------------------------------------------- style
PE_F, PE_S = "#e8f0fb", "#35507a"
A_F, A_S = "#dbe8f7", "#3f6fae"
B_F, B_S = "#dcefdc", "#3a8a4a"
D_F, D_S = "#f4f4f4", "#a0a0a0"
REG_F, REG_S = "#fff3cc", "#9a7b1c"
ARI_F, ARI_S = "#eef2f7", "#44546a"
CTL_F, CTL_S = "#f1eaf8", "#6a4c93"
SHADOW = ('<filter id="shd" x="-10%" y="-10%" width="130%" height="140%">'
          '<feGaussianBlur in="SourceAlpha" stdDeviation="1.3"/><feOffset dy="1.2" result="o"/>'
          '<feComponentTransfer><feFuncA type="linear" slope="0.22"/></feComponentTransfer>'
          '<feMerge><feMergeNode/><feMergeNode in="SourceGraphic"/></feMerge></filter>')


def sub(base: str, idx: str, size=12) -> str:
    return f'{base}<tspan baseline-shift="sub" font-size="{size * 0.72:.1f}">{idx}</tspan>'


def box(s, x, y, w, h, fill, stroke, rx=6, sw=1.3, shadow=True, dash=None):
    f = ' filter="url(#shd)"' if shadow else ""
    d = f' stroke-dasharray="{dash}"' if dash else ""
    s.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{stroke}" '
          f'stroke-width="{sw}"{f}{d}/>')


def pill(s, x, y, t, color):
    w = 8 + 7.2 * len(t)
    s.add(f'<rect x="{x - w / 2}" y="{y - 10}" width="{w}" height="20" rx="10" fill="#fff" '
          f'stroke="{color}" stroke-width="1.4"/>')
    s.text(x, y, t, size=11.5, color=color, weight="bold")


# ---------------------------------------------------------------------- array (+ PE callout)
def fig_arch(out: pathlib.Path) -> None:
    s = Svg(1460, 900)
    n, K = 4, 4                                  # drawn array size and tile depth
    P, G = 66, 96                                # PE size and pitch
    X0, Y0 = 430, 395                            # PE(0,0)
    C, CG = 26, 29                               # data cell size and pitch
    px = lambda j: X0 + j * G
    py = lambda i: Y0 + i * G

    s.text(40, 26, "(a)  Array", size=16, weight="bold", anchor="start")

    # ---------------- output collector (top)
    ob_y = 56
    box(s, px(0) - 14, ob_y, (n - 1) * G + P + 28, 30, "#fdeedd", C_R, rx=5)
    s.text(px(0) + ((n - 1) * G + P) / 2, ob_y + 15,
           "column outputs: C[i][j] → out_data[j], one per 2 cycles", size=12, color="#8a4a10")

    # ---------------- B: column skew + data staircase (top)
    for j in range(n):
        x = px(j) + 10
        for q in range(j + K):
            y = Y0 - 18 - (q + 1) * CG
            if q < j:
                box(s, x, y, C, C, D_F, D_S, rx=3, sw=1, shadow=False, dash="3,2")
            else:
                box(s, x, y, C, C, B_F, B_S, rx=3, sw=1.1, shadow=False)
                s.text(x + C / 2, y + C / 2, sub("b", f"{q - j}{j}"), size=12, color="#1f4f28")
        s.line([(x + C / 2, Y0 - 16), (x + C / 2, Y0 - 1)], B_S, sw=1.6)
        # result output path to the collector (right side of the column)
        xo = px(j) + P - 12
        s.line([(xo, Y0 - 1), (xo, ob_y + 31)], C_R, sw=1.6, dash="5,3")
    s.add(f'<rect x="{px(0) - 8}" y="{Y0 - 18 - (n - 1 + K) * CG - 8}" width="{(n - 1) * G + 50}" '
          f'height="{(n - 1 + K) * CG + 12}" rx="8" fill="none" stroke="#9fb7a3" stroke-dasharray="6,4"/>')
    s.text(px(0) - 20, Y0 - 18 - 5 * CG, "B tile (K×N), one row per cycle", size=12,
           anchor="end", color=B_S, weight="bold")
    s.text(px(0) - 20, Y0 - 18 - 5 * CG + 18, "column j delayed j cycles", size=11.5,
           anchor="end", color="#555")

    # ---------------- A: row skew + data staircase (left)
    for i in range(n):
        y = py(i) + 12
        for q in range(i + K):
            x = X0 - 18 - (q + 1) * CG
            if q < i:
                box(s, x, y, C, C, D_F, D_S, rx=3, sw=1, shadow=False, dash="3,2")
            else:
                box(s, x, y, C, C, A_F, A_S, rx=3, sw=1.1, shadow=False)
                s.text(x + C / 2, y + C / 2, sub("a", f"{i}{q - i}"), size=12, color="#1d3f70")
        s.line([(X0 - 16, y + C / 2), (X0 - 1, y + C / 2)], A_S, sw=1.6)
    s.add(f'<rect x="{X0 - 18 - (n - 1 + K) * CG - 8}" y="{py(0) + 4}" width="{(n - 1 + K) * CG + 12}" '
          f'height="{(n - 1) * G + 42}" rx="8" fill="none" stroke="#9db0cc" stroke-dasharray="6,4"/>')
    s.text(X0 - 18 - (n - 1 + K) * CG - 6, py(n - 1) + 72, "A tile (N×K), one column per cycle",
           size=12, anchor="start", color=A_S, weight="bold")
    s.text(X0 - 18 - (n - 1 + K) * CG - 6, py(n - 1) + 90, "row i delayed i cycles (+ v, l)",
           size=11.5, anchor="start", color="#555")

    # ---------------- PE grid
    for i in range(n):
        for j in range(n):
            x, y = px(j), py(i)
            hl = (i, j) == (1, n - 1)
            box(s, x, y, P, P, "#d6e4f7" if hl else PE_F, "#c0392b" if hl else PE_S, rx=8,
                sw=2.2 if hl else 1.4)
            s.text(x + P / 2, y + P / 2 - 7, "PE", size=14, weight="bold", color="#1d2b4a")
            s.text(x + P / 2, y + P / 2 + 11, f"{i},{j}", size=11, color="#4a5a78")
            if j < n - 1:
                s.line([(x + P + 1, y + 25), (px(j + 1) - 1, y + 25)], A_S, sw=1.6)
            if i < n - 1:
                s.line([(x + 23, y + P + 1), (x + 23, py(i + 1) - 1)], B_S, sw=1.6)
                s.line([(x + P - 12, py(i + 1) - 1), (x + P - 12, y + P + 1)], C_R, sw=1.6, dash="5,3")
        x = px(n - 1) + P
        s.line([(x + 1, py(i) + 25), (x + 18, py(i) + 25)], A_S, sw=1.6)
    for j in range(n):
        x = px(j)
        s.line([(x + P - 12, py(n - 1) + P + 22), (x + P - 12, py(n - 1) + P + 1)], C_R, sw=1.6, dash="5,3")
        s.text(x + P - 12, py(n - 1) + P + 32, "0", size=11, color=C_R)
    s.text(px(0) + ((n - 1) * G + P) / 2, py(n - 1) + P + 54, "N×N PE array (4×4 shown; N = 8 and 16 implemented)",
           size=12, color="#333")

    # ---------------- tile controller
    cx, cy = 40, 56
    box(s, cx, cy, 250, 92, CTL_F, CTL_S, rx=7)
    s.text(cx + 125, cy + 18, "Tile controller", size=13.5, weight="bold", color="#4a2f6e")
    s.text(cx + 125, cy + 42, "in_ready = ¬(in_valid ∧ in_last", size=11.5)
    s.text(cx + 125, cy + 59, "∧ gap &lt; 2N−1)", size=11.5)
    s.text(cx + 125, cy + 77, "accepted beat → v, l", size=11.5, color="#555")
    s.line([(cx + 125, cy + 93), (cx + 125, py(0) - 30), (X0 - 40, py(0) - 30), (X0 - 40, py(0) + 8)],
           C_CTL, sw=1.4, dash="4,3")
    s.text(cx + 133, py(0) - 42, "v, l travel with a", size=11, anchor="start", color=C_CTL)

    # ---------------- legend (panel a)
    ly = 860
    leg = [(A_S, None, "a (9 b), v, l  →"), (B_S, None, "b (9 b)  ↓"), (C_R, "5,3", "result chain sh (33 b)  ↑"),
           (C_CTL, "4,3", "control")]
    for (c, d, t), x in zip(leg, (40, 230, 400, 640)):
        s.line([(x, ly), (x + 34, ly)], c, sw=1.8, dash=d)
        s.text(x + 42, ly, t, size=12, anchor="start")
    box(s, 760, ly - 9, 18, 18, D_F, D_S, rx=3, sw=1, shadow=False, dash="3,2")
    s.text(784, ly, "skew slot (one cycle of delay)", size=12, anchor="start")

    # ---------------- (b) PE callout
    bx, by, bw, bh = 1030, 120, 400, 640
    hx, hy = px(n - 1), py(1)
    for (x1, y1), (x2, y2) in (((hx + P, hy), (bx, by)), ((hx + P, hy + P), (bx, by + bh))):
        s.add(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="#c0392b" stroke-width="1" '
              f'stroke-dasharray="4,4" opacity="0.7"/>')
    box(s, bx, by, bw, bh, "#fbfcfe", "#c0392b", rx=10, sw=1.6)
    s.text(bx, by - 18, "(b)  Processing element", size=16, weight="bold", anchor="start")
    cxm = bx + bw / 2

    def blk(y, h, t1, t2="", fill=ARI_F, stroke=ARI_S, w=220, x=None):
        x = cxm - w / 2 if x is None else x
        box(s, x, y, w, h, fill, stroke, rx=6)
        if t2:
            s.text(x + w / 2, y + h / 2 - 8, t1, size=12.5, weight="bold")
            s.text(x + w / 2, y + h / 2 + 9, t2, size=10.5, color="#555")
        else:
            s.text(x + w / 2, y + h / 2, t1, size=12.5, weight="bold")
        return x, y, w, h

    # inputs and pipeline registers
    s.line([(cxm - 60, by - 2), (cxm - 60, by + 26)], B_S, sw=1.6)
    s.text(cxm - 52, by + 10, "b_in", size=11, anchor="start", color=B_S)
    blk(by + 28, 26, "b_q", fill=REG_F, stroke=REG_S, w=56, x=cxm - 88)
    s.line([(bx - 2, by + 98), (bx + 40, by + 98)], A_S, sw=1.6)
    s.text(bx + 4, by + 86, "a_in", size=11, anchor="start", color=A_S)
    blk(by + 85, 26, "a_q", fill=REG_F, stroke=REG_S, w=56, x=bx + 42)
    s.line([(bx + 98, by + 98), (bx + bw + 2, by + 98)], A_S, sw=1.6)
    s.text(bx + bw - 4, by + 86, "a_out", size=11, anchor="end", color=A_S)
    s.line([(cxm - 60, by + 54), (cxm - 60, by + 129)], B_S, sw=1.6)
    s.line([(cxm - 96, by + 54), (cxm - 96, by + 70), (bx + 20, by + 70), (bx + 20, by + bh + 2)], B_S, sw=1.6)
    s.text(bx + 26, by + bh - 10, "b_out", size=11, anchor="start", color=B_S)

    blk(by + 130, 44, "Booth encoder", "radix-4, 5 digits ∈ {0, ±1, ±2}")
    s.line([(cxm, by + 174), (cxm, by + 199)])
    s.line([(bx + 70, by + 111), (bx + 70, by + 222), (cxm - 111, by + 222)], A_S, sw=1.6)
    blk(by + 200, 44, "Partial products", "5 × 10 b + 5 neg bits")
    s.line([(cxm, by + 244), (cxm, by + 269)])
    blk(by + 270, 64, "Dadda tree", "7 rows → 2 · 4 levels · 41 FA + 27 HA")
    s.line([(cxm - 40, by + 334), (cxm - 40, by + 359)])
    s.line([(cxm + 40, by + 334), (cxm + 40, by + 359)])
    blk(by + 360, 44, "Sklansky CPA", "32 b, 5 prefix levels")
    s.line([(cxm, by + 404), (cxm, by + 432)])
    s.text(cxm + 8, by + 420, "sum", size=11, anchor="start", color="#444")
    # acc and sh
    blk(by + 434, 40, "acc ← v ? (l ? 0 : sum) : acc", fill=REG_F, stroke=REG_S, w=250)
    s.line([(cxm + 125, by + 454), (cxm + 160, by + 454), (cxm + 160, by + 302), (cxm + 111, by + 302)])
    s.text(cxm + 172, by + 380, "acc row", size=10.5, anchor="start", color="#444", )
    s.line([(cxm, by + 474), (cxm, by + 509)])
    blk(by + 510, 40, "sh ← (v ∧ l) ? sum : sh_in", fill="#fdeedd", stroke=C_R, w=250)
    s.line([(cxm + 70, by + bh + 2), (cxm + 70, by + 551)], C_R, sw=1.6, dash="5,3")
    s.text(cxm + 78, by + bh - 10, "sh_in (from below)", size=11, anchor="start", color=C_R)
    s.line([(cxm + 125, by + 530), (bx + bw - 18, by + 530), (bx + bw - 18, by - 2)], C_R, sw=1.6, dash="5,3")
    s.text(bx + bw - 24, by + 10, "sh_out", size=11, anchor="end", color=C_R)
    s.text(cxm, by + 600, "85 flip-flops per PE", size=11.5, color="#555")
    s.save(out / "fig_arch.svg")


# ---------------------------------------------------------------------- PE (detailed, with critical path)
def fig_pe(out: pathlib.Path) -> None:
    s = Svg(1330, 560)

    def blk(x, y, w, h, t1, t2="", fill=ARI_F, stroke=ARI_S):
        box(s, x, y, w, h, fill, stroke, rx=6)
        if t2:
            s.text(x + w / 2, y + 22, t1, size=13, weight="bold")
            s.text(x + w / 2, y + 40, t2, size=10.5, color="#555")
        else:
            s.text(x + w / 2, y + h / 2, t1, size=13, weight="bold")

    def reg(x, y, w, t):
        box(s, x, y, w, 28, REG_F, REG_S, rx=4)
        s.add(f'<polyline points="{x},{y + 20} {x + 6},{y + 24} {x},{y + 28}" fill="none" stroke="{REG_S}" '
              f'stroke-width="1"/>')
        s.text(x + w / 2, y + 14, t, size=12, weight="bold")

    def mux(x, y, h, label):
        s.add(f'<polygon points="{x},{y} {x + 24},{y + 10} {x + 24},{y + h - 10} {x},{y + h}" fill="#ffffff" '
              f'stroke="#333" stroke-width="1.3" filter="url(#shd)"/>')
        s.text(x + 12, y + h + 13, label, size=10.5, color="#555")

    box(s, 60, 50, 1080, 460, "#fbfcfe", "#35507a", rx=12, sw=1.6, shadow=False, dash="8,4")
    s.text(76, 70, "PE(i, j)", size=15, weight="bold", anchor="start", color="#1d2b4a")

    # lanes: a (y=112), v/l (y=146) left -> right; b top -> bottom (x=150)
    s.text(16, 112, "a_in", size=12, color=A_S, anchor="start")
    reg(92, 98, 48, "a_q")
    s.line([(48, 112), (91, 112)], A_S, sw=1.6)
    s.line([(140, 112), (1176, 112)], A_S, sw=1.6)
    s.text(1182, 112, "a_out", size=12, color=A_S, anchor="start")
    s.text(16, 150, "v_in, l_in", size=12, color=A_S, anchor="start")
    reg(92, 136, 48, "v, l")
    s.line([(76, 150), (91, 150)], A_S, sw=1.6)
    s.line([(140, 150), (1176, 150)], A_S, sw=1.6)
    s.text(1182, 150, "v_out, l_out", size=12, color=A_S, anchor="start")
    s.text(232, 18, "b_in", size=12, color=B_S)
    reg(208, 186, 48, "b_q")
    s.line([(232, 28), (232, 185)], B_S, sw=1.6)
    s.line([(208, 200), (180, 200), (180, 538)], B_S, sw=1.6)
    s.text(186, 546, "b_out", size=12, color=B_S, anchor="start")

    # datapath row (y = 250..330)
    blk(208, 250, 120, 72, "Booth enc.", "radix-4, 5 groups")
    s.line([(232, 214), (232, 249)], B_S, sw=1.6)
    blk(360, 250, 120, 72, "PP select", "5 × 10 b + neg")
    s.line([(328, 282), (359, 282)])
    s.line([(120, 126), (120, 230), (420, 230), (420, 249)], A_S, sw=1.6)
    blk(512, 236, 150, 100, "Dadda tree", "7 → 2 rows, 4 levels")
    s.text(587, 293, "41 FA + 27 HA", size=10.5, color="#555")
    s.line([(480, 282), (511, 282)])
    s.text(587, 208, "const −Σ2^(9+2g)", size=10.5, color="#555")
    s.line([(587, 216), (587, 235)])
    blk(694, 250, 130, 72, "Sklansky CPA", "32 b, 5 levels")
    s.line([(662, 268), (693, 268)])
    s.line([(662, 296), (693, 296)])
    s.text(678, 260, "S", size=10, color="#555")
    s.text(678, 306, "C", size=10, color="#555")
    mux(862, 248, 68, "l_q ? 0 : sum")
    s.line([(824, 282), (861, 282)])
    s.text(843, 272, "sum", size=10.5, color="#555")
    s.text(852, 258, "0", size=10.5)
    s.line([(856, 258), (861, 258)], arrow=False)
    mux(926, 248, 68, "en = v_q")
    s.line([(886, 282), (925, 282)])
    reg(984, 268, 56, "acc")
    s.line([(950, 282), (983, 282)])
    s.text(1012, 258, "32 b", size=10.5, color="#555")
    s.line([(1040, 282), (1064, 282), (1064, 372), (630, 372), (630, 337)])
    s.text(830, 384, "accumulator = one row of the tree (fused MAC)", size=10.5, color="#555")
    # controls from the v/l lane
    s.line([(874, 150), (874, 251)], C_CTL, sw=1.1, dash="3,3")
    s.line([(938, 150), (938, 251)], C_CTL, sw=1.1, dash="3,3")
    # result chain
    s.line([(843, 282), (843, 440), (861, 440)])
    mux(862, 410, 68, "load = v_q ∧ l_q")
    s.line([(886, 444), (983, 444)])
    reg(984, 430, 56, "sh")
    s.line([(1040, 444), (1100, 444), (1100, 22)], C_R, sw=1.6, dash="5,3")
    s.text(1108, 26, "sh_out, sh_v_out → PE(i−1, j)", size=12, color=C_R, anchor="start")
    s.line([(760, 538), (760, 468), (861, 468)], C_R, sw=1.6, dash="5,3")
    s.text(766, 546, "sh_in, sh_v_in ← PE(i+1, j)", size=12, color=C_R, anchor="start")

    # critical path overlay
    cp = [(214, 214), (214, 312), (360, 312), (512, 312), (662, 312), (694, 312), (824, 312),
          (850, 312), (850, 296), (983, 290)]
    s.line(cp, C_CP, sw=3, dash="9,4")
    pill(s, 344, 344, "Booth + PP 0.21 ns", C_CP)
    pill(s, 556, 356, "Dadda 0.37 ns", C_CP)
    pill(s, 759, 344, "CPA 0.35 ns", C_CP)
    pill(s, 1000, 226, "select 0.09 ns", C_CP)
    s.text(76, 480, "critical path (post-route, 8×8):", size=12, color=C_CP, weight="bold", anchor="start")
    s.text(76, 498, "b_q → … → acc, 1.02 ns of logic", size=12, color=C_CP, anchor="start")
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
                s.line([(x, y - 2), (x, y - 14)], col, sw=1.2)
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
