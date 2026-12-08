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
        colors = {C_A, C_B, C_R, C_CTL, C_CP, "#222222", "#222"}
        defs = "".join(
            f'<marker id="ah-{c[1:]}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" '
            f'markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="{c}"/></marker>'
            for c in colors)
        body = "\n".join(self.el)
        path.write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w} {self.h}" width="{self.w}" '
            f'height="{self.h}" font-family="{FONT}"><defs>{defs}</defs>'
            f'<rect width="100%" height="100%" fill="#ffffff"/>\n{body}\n</svg>\n', encoding="utf-8")


# ---------------------------------------------------------------------- array
def fig_arch(out: pathlib.Path) -> None:
    s = Svg(1260, 1000)
    P, G = 70, 112                       # PE size, PE pitch
    X0, Y0 = 420, 320                    # PE(0,0) top-left
    slots = [0, 1, 2, None, 3]           # drawn index; None = ellipsis
    names = ["0", "1", "2", "", "N−1"]
    px = lambda k: X0 + k * G
    py = lambda k: Y0 + k * G

    # ---------------- PE grid
    for r, rn in enumerate(names):
        for c, cn in enumerate(names):
            x, y = px(c), py(r)
            if rn == "" or cn == "":
                if rn == "" and cn == "":
                    s.text(x + P / 2, y + P / 2, "⋱", size=26, color="#777")
                elif rn == "":
                    s.text(x + P / 2, y + P / 2, "⋮", size=26, color="#777")
                else:
                    s.text(x + P / 2, y + P / 2, "⋯", size=26, color="#777")
                continue
            s.rect(x, y, P, P, fill=PE_FILL, stroke="#1d2b4a", sw=1.5, rx=6)
            s.text(x + P / 2, y + P / 2 - 9, "PE", size=14, weight="bold")
            s.text(x + P / 2, y + P / 2 + 10, f"({rn},{cn})", size=11, italic=True)

    ya = lambda r: py(r) + 22           # a/v/l rail inside a row
    xb = lambda c: px(c) + 20           # b rail inside a column
    xr = lambda c: px(c) + P - 14       # result rail
    for r in range(5):
        for c in range(4):
            if names[r] == "":
                continue
            x1 = px(c) + P
            x2 = px(c + 1)
            s.line([(x1, ya(r)), (x2 - 1, ya(r))], C_A)
    for c in range(5):
        if names[c] == "":
            continue
        for r in range(4):
            y1 = py(r) + P
            y2 = py(r + 1)
            s.line([(xb(c), y1), (xb(c), y2 - 1)], C_B)
            s.line([(xr(c), y2), (xr(c), y1 + 1)], C_R, dash="5,3")
        # bottom of the result chain: constant 0
        s.line([(xr(c), py(4) + P + 26), (xr(c), py(4) + P + 1)], C_R, dash="5,3")
        s.text(xr(c), py(4) + P + 36, "0", size=11, color=C_R)
        # out of the array at the top: result output of column c
        s.line([(xr(c), py(0)), (xr(c), 52)], C_R, dash="5,3")
        s.text(xr(c) + 2, 40, f"out[{names[c]}]", size=11, color=C_R)

    # ---------------- B side: sign extension + column skew (triangle)
    s.text(X0 - 36, 118, "in_b", size=12, anchor="end", color=C_B, weight="bold")
    s.text(X0 - 36, 134, "(B[k][·], 8 b)", size=10, anchor="end", color="#555")
    for c in range(5):
        if names[c] == "":
            s.text(xb(c) + 20, 200, "⋯", size=22, color="#777")
            continue
        x = xb(c)
        s.text(x, 74, f"B[k][{names[c]}]", size=10, color=C_B)
        s.rect(x - 15, 88, 30, 20, fill=BLK_FILL, stroke="#666", sw=1)
        s.text(x, 98, "SX", size=9)
        s.reg(x - 11, 116, label="")
        n = [0, 1, 2, None, 4][c]
        ys = 150
        if n is None:
            continue
        for m in range(n):
            if c == 4 and m == 2:
                s.text(x, ys + m * 28 + 10, "⋮", size=16, color="#777")
                continue
            s.reg(x - 11, ys + m * 28)
        s.line([(x, 108), (x, 116)], C_B, arrow=False)
        s.line([(x, 138), (x, py(0) - 1)], C_B)
    s.text(px(4) + P + 22, 210, "column skew:", size=11, anchor="start", color="#444")
    s.text(px(4) + P + 22, 226, "column j delayed j cycles", size=11, anchor="start", color="#444")
    s.text(px(4) + P + 22, 242, "(N(N−1)/2 × 9 b)", size=11, anchor="start", color="#444")

    # ---------------- A side: sign extension + row skew (triangle)
    for r in range(5):
        if names[r] == "":
            s.text(250, ya(r) + 20, "⋮", size=22, color="#777")
            continue
        y = ya(r)
        s.text(46, y, f"A[{names[r]}][k]", size=10, color=C_A, anchor="start")
        s.rect(112, y - 10, 30, 20, fill=BLK_FILL, stroke="#666", sw=1)
        s.text(127, y, "SX", size=9)
        s.reg(150, y - 11)
        n = [0, 1, 2, None, 4][r]
        s.line([(142, y), (150, y)], C_A, arrow=False)
        xs = X0 - 34
        for m in range(n):
            if r == 4 and m == 2:
                s.text(xs - m * 32 + 11, y, "⋯", size=16, color="#777")
                continue
            s.reg(xs - m * 32, y - 11)
        s.line([(172, y), (X0 - 1, y)], C_A)
    s.text(46, py(0) - 40, "in_a (A[·][k], 8 b)", size=12, anchor="start", color=C_A, weight="bold")
    s.text(176, py(4) + P + 18, "row skew: row i delayed i cycles", size=11, anchor="start", color="#444")
    s.text(176, py(4) + P + 34, "(a 9 b + v + l, N(N−1)/2 × 11 b)", size=11, anchor="start", color="#444")

    # ---------------- tile controller
    cx, cy = 40, 140
    s.rect(cx, cy, 236, 104, fill="#f7f0fb", stroke="#6a3d8f", sw=1.4, rx=6)
    s.text(cx + 118, cy + 18, "Tile controller", size=13, weight="bold", color="#4a2a66")
    s.text(cx + 118, cy + 40, "gap: cycles since last tile end", size=10.5)
    s.text(cx + 118, cy + 58, "in_ready = ¬(in_valid ∧ in_last", size=10.5)
    s.text(cx + 118, cy + 74, "∧ gap &lt; 2N−1)", size=10.5)
    s.text(cx + 118, cy + 92, "beat → v = accept, l = in_last", size=10.5)
    s.text(cx, cy - 30, "in_valid, in_last, in_a_signed, in_b_signed", size=10.5, anchor="start", color=C_CTL)
    s.line([(cx + 60, cy - 20), (cx + 60, cy - 1)], C_CTL)
    s.line([(cx + 180, cy - 1), (cx + 180, cy - 20)], C_CTL)
    s.text(cx + 186, cy - 12, "in_ready", size=10.5, anchor="start", color=C_CTL)
    s.line([(cx + 118, cy + 105), (cx + 118, ya(0) - 30), (160, ya(0) - 30), (160, ya(0) - 12)],
           C_CTL, dash="3,3")
    s.text(cx + 124, ya(0) - 42, "v, l: enter the row skew with a", size=10, anchor="start", color=C_CTL)

    # ---------------- legend
    lx, ly = 40, 930
    items = [(C_A, None, "a (9 b), v, l → right"), (C_B, None, "b (9 b) → down"),
             (C_R, "5,3", "result chain sh, sh_v (33 b) → up, out at top"), (C_CTL, "3,3", "control")]
    for (c, d, t), x in zip(items, (lx, lx + 250, lx + 470, lx + 900)):
        s.line([(x, ly), (x + 38, ly)], c, dash=d)
        s.text(x + 46, ly, t, size=11.5, anchor="start")
    s.reg(lx, ly + 24)
    s.text(lx + 30, ly + 35, "register", size=11.5, anchor="start")
    s.rect(lx + 110, ly + 26, 30, 18, fill=BLK_FILL, stroke="#666", sw=1)
    s.text(lx + 125, ly + 35, "SX", size=9)
    s.text(lx + 148, ly + 35, "8 b → 9 b sign/zero extension (per beat mode bit)", size=11.5, anchor="start")
    s.save(out / "fig_arch.svg")


# ---------------------------------------------------------------------- PE
def fig_pe(out: pathlib.Path) -> None:
    s = Svg(1300, 630)

    def blk(x, y, w, h, t1, t2="", fill=BLK_FILL):
        s.rect(x, y, w, h, fill=fill, stroke="#333", sw=1.3, rx=5)
        if t2:
            s.text(x + w / 2, y + h / 2 - 9, t1, size=13, weight="bold")
            s.text(x + w / 2, y + h / 2 + 10, t2, size=10.5, color="#444")
        else:
            s.text(x + w / 2, y + h / 2, t1, size=13, weight="bold")

    def mux(x, y, h, label):
        s.add(f'<polygon points="{x},{y} {x + 22},{y + 10} {x + 22},{y + h - 10} {x},{y + h}" '
              f'fill="#fff" stroke="#333" stroke-width="1.3"/>')
        s.text(x + 11, y + h + 12, label, size=10, color="#444")

    # PE boundary
    s.rect(110, 70, 900, 470, fill="#fbfcfe", stroke="#1d2b4a", sw=1.8, rx=10, dash="8,4")
    s.text(130, 90, "PE (i, j)", size=15, weight="bold", anchor="start", color="#1d2b4a")

    # input registers
    s.text(40, 180, "a_in", size=12, color=C_A, anchor="start")
    s.text(40, 230, "v_in, l_in", size=12, color=C_A, anchor="start")
    s.reg(150, 168, 34, 24, "a_q")
    s.reg(150, 218, 34, 24, "v,l")
    s.line([(76, 180), (149, 180)], C_A)
    s.line([(106, 230), (149, 230)], C_A)
    s.text(290, 22, "b_in", size=12, color=C_B)
    s.reg(273, 100, 34, 24, "b_q")
    s.line([(290, 32), (290, 99)], C_B)
    # pass-through to neighbours
    s.line([(184, 180), (230, 180), (230, 150), (1060, 150)], C_A)
    s.text(1066, 150, "a_out", size=12, color=C_A, anchor="start")
    s.line([(184, 230), (210, 230), (210, 520), (1060, 520)], C_A)
    s.text(1066, 520, "v_out, l_out", size=12, color=C_A, anchor="start")
    s.line([(307, 112), (330, 112), (330, 90), (1040, 90), (1040, 590)], C_B)
    s.text(1046, 600, "b_out", size=12, color=C_B, anchor="start")

    # datapath
    blk(255, 180, 110, 62, "Booth enc.", "radix-4, 5 groups")
    s.line([(290, 124), (290, 179)], C_B)
    blk(255, 280, 110, 62, "PP select", "5 × 10 b + neg")
    s.line([(310, 242), (310, 279)])
    s.text(316, 262, "neg/one/two", size=9.5, anchor="start", color="#444")
    s.line([(184, 180), (240, 180), (240, 311), (254, 311)], C_A)
    blk(410, 250, 150, 120, "Dadda tree", "7 rows → 2, 4 levels")
    s.text(485, 342, "41 FA + 27 HA", size=10.5, color="#444")
    s.line([(365, 311), (409, 311)])
    s.text(384, 300, "PP", size=10, color="#444")
    s.text(485, 228, "const −Σ2^(9+2g)", size=10, color="#444")
    s.line([(485, 236), (485, 249)])
    blk(600, 280, 130, 62, "Sklansky CPA", "32 b, 5 levels")
    s.line([(560, 300), (599, 300)])
    s.line([(560, 322), (599, 322)])
    s.text(580, 290, "S", size=9.5, color="#444")
    s.text(580, 332, "C", size=9.5, color="#444")
    s.text(752, 300, "sum", size=11, color="#444")
    # acc update
    mux(780, 250, 70, "l_q ? 0 : sum")
    s.line([(730, 311), (760, 311), (760, 295), (779, 295)])
    s.text(770, 268, "0", size=10)
    s.line([(766, 268), (779, 268)], arrow=False)
    mux(840, 250, 70, "en = v_q")
    s.line([(802, 285), (839, 285)])
    s.reg(890, 268, 44, 30, "acc")
    s.line([(862, 285), (889, 285)])
    s.text(912, 258, "32 b", size=10, color="#444")
    s.line([(934, 283), (960, 283), (960, 400), (485, 400), (485, 371)])
    s.text(700, 412, "acc as one row of the tree (fused MAC)", size=10.5, color="#444")
    # result chain
    mux(780, 440, 70, "load ? sum : sh_in")
    s.line([(760, 311), (760, 455), (779, 455)])
    s.reg(880, 458, 44, 30, "sh")
    s.line([(802, 475), (879, 475)])
    s.text(791, 432, "load = v_q ∧ l_q", size=10.5, color="#444")
    s.line([(924, 473), (990, 473), (990, 30)], C_R, dash="5,3")
    s.text(996, 34, "sh_out, sh_v_out (to PE(i−1, j))", size=12, color=C_R, anchor="start")
    s.line([(700, 590), (700, 490), (779, 490)], C_R, dash="5,3")
    s.text(706, 604, "sh_in, sh_v_in (from PE(i+1, j))", size=12, color=C_R, anchor="start")

    # critical path overlay
    cp = [(296, 124), (296, 330), (600, 330), (730, 330), (772, 330), (772, 296), (842, 296),
          (842, 290), (889, 290)]
    s.line(cp, C_CP, sw=3.2, arrow=True, dash="9,4")
    s.text(140, 300, "critical path", size=12, color=C_CP, weight="bold", anchor="start")
    s.text(140, 318, "(post-route, 8×8):", size=11, color=C_CP, anchor="start")
    s.text(372, 205, "0.21 ns", size=11, color=C_CP, anchor="start", weight="bold")
    s.text(485, 270, "0.37 ns", size=11, color=C_CP, weight="bold")
    s.text(665, 268, "0.35 ns", size=11, color=C_CP, weight="bold")
    s.text(832, 232, "0.09 ns", size=11, color=C_CP, weight="bold")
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
