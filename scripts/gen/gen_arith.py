#!/usr/bin/env python3
"""Generator for the hand-designed arithmetic of the PE.

Design files (rtl/pe/gen/):
  sa_tree_mac.v : Dadda tree of the fused MAC (5 Booth PPs + neg bits + 32-bit acc + constant)
                  reduced to 2 rows x 32, built from explicit sa_fa / sa_ha instances
  sa_cpa32.v    : 32-bit parallel-prefix adder, one module; parameter ARCH selects
                  0 ripple, 1 Sklansky, 2 Kogge-Stone, 3 Brent-Kung, 4 Han-Carlson
Experiment-only files (rtl/exp/gen/):
  exp_tree_mul.v : tree of the stand-alone multiplier (2 rows x 18)
  exp_tree_csa.v : tree of the carry-save MAC (PPs + neg + acc_s + acc_c + const, 2 rows x 32)
  exp_cpa18.v    : 18-bit prefix adder, same ARCH encoding

The structure (which bits go into which full adder, which prefix nodes exist) is
decided here, by the algorithms below - not by the synthesis tool. A statistics file
(tree heights per stage, FA/HA counts, prefix node counts and depth) is written too.

Booth dot-matrix (multiplicand X = a_q, multiplier Y = b_q, both 9-bit two's complement):
  row g (g = 0..4) = PP_g * 4^g, PP_g = 10-bit value with bits pp_g[8:0] = m^neg and
  pp_g[9] = ~(m9^neg) (sign-extension elimination: -s*2^9 = ~s*2^9 - 2^9), plus neg_g at
  column 2g. The -2^9*4^g terms of all rows are folded into one constant row.
"""
from __future__ import annotations

import argparse
import json
import math
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "rtl" / "pe" / "gen"
OUT_EXP = ROOT / "rtl" / "exp" / "gen"
ARCHS = ["rc", "sk", "ks", "bk", "hc"]
ARCH_NAME = {"rc": "ripple", "sk": "Sklansky", "ks": "Kogge-Stone", "bk": "Brent-Kung", "hc": "Han-Carlson"}

# simple unit-delay model used only to order FA inputs (earliest bits first)
D_FA_S, D_FA_C, D_HA_S, D_HA_C = 2.0, 1.5, 1.0, 1.0
T_ACC, T_CONST, T_NEG, T_PP = 0.0, 0.0, 1.0, 2.5


class Sig:
    __slots__ = ("name", "t")

    def __init__(self, name: str, t: float):
        self.name, self.t = name, t


def booth_matrix(width: int, acc_rows: list[str]) -> list[list[Sig]]:
    cols: list[list[Sig]] = [[] for _ in range(width)]
    const = 0
    for g in range(5):
        for k in range(10):
            c = 2 * g + k
            if c < width:
                cols[c].append(Sig(f"pp{g}[{k}]", T_PP))
        cols[2 * g].append(Sig(f"neg[{g}]", T_NEG))
        const -= 1 << (9 + 2 * g)
    for r in acc_rows:
        for c in range(width):
            cols[c].append(Sig(f"{r}[{c}]", T_ACC))
    const %= 1 << width
    for c in range(width):
        if (const >> c) & 1:
            cols[c].append(Sig("1'b1", T_CONST))
    return cols


def dadda(cols: list[list[Sig]], order: str = "arrival"):
    """Reduce a dot matrix to two rows. Returns (rows, instances, stats)."""
    width = len(cols)
    maxh = max(len(c) for c in cols)
    seq = [2]
    while seq[-1] < maxh:
        seq.append(math.floor(seq[-1] * 1.5))
    targets = [d for d in reversed(seq) if d < maxh]
    inst, stats = [], {"heights": [[len(c) for c in cols]], "targets": targets}
    n_fa = n_ha = 0
    for st, d in enumerate(targets):
        new: list[list[Sig]] = [[] for _ in range(width)]
        for c in range(width):
            bits = list(cols[c])
            if order == "arrival":
                bits.sort(key=lambda s: s.t)
            k = 0
            while len(bits) + len(new[c]) > d:
                excess = len(bits) + len(new[c]) - d
                if excess == 1 or len(bits) == 2:
                    a, b = bits[:2]; bits = bits[2:]
                    s, co = f"t{st}_c{c}_h{k}_s", f"t{st}_c{c}_h{k}_c"
                    inst.append(_inst("sa_ha", f"u_t{st}_c{c}_h{k}", [("a", a.name), ("b", b.name), ("s", s), ("co", co)]))
                    tt = max(a.t, b.t)
                    new[c].append(Sig(s, tt + D_HA_S))
                    if c + 1 < width:
                        new[c + 1].append(Sig(co, tt + D_HA_C))
                    n_ha += 1
                else:
                    assert len(bits) >= 3, f"Dadda infeasible at stage {st} column {c}"
                    a, b, ci = bits[:3]; bits = bits[3:]
                    s, co = f"t{st}_c{c}_f{k}_s", f"t{st}_c{c}_f{k}_c"
                    inst.append(_inst("sa_fa", f"u_t{st}_c{c}_f{k}",
                                      [("a", a.name), ("b", b.name), ("ci", ci.name), ("s", s), ("co", co)]))
                    tt = max(a.t, b.t, ci.t)
                    new[c].append(Sig(s, tt + D_FA_S))
                    if c + 1 < width:
                        new[c + 1].append(Sig(co, tt + D_FA_C))
                    n_fa += 1
                k += 1
            new[c].extend(bits)
        cols = new
        stats["heights"].append([len(c) for c in cols])
    assert max(len(c) for c in cols) <= 2
    rows = [[c[i].name if i < len(c) else "1'b0" for c in cols] for i in range(2)]
    stats.update(stages=len(targets), fa=n_fa, ha=n_ha,
                 est_delay=max(s.t for c in cols for s in c))
    return rows, inst, stats


def _inst(cell: str, name: str, pins: list[tuple[str, str]]) -> str:
    w = max(len(p) for p, _ in pins)
    body = ",\n".join(f"        .{p:<{w}} ({n})" for p, n in pins)
    return f"    {cell} {name} (\n{body}\n    );"


def emit_tree(name: str, width: int, acc_rows: list[str], order: str, outdir: pathlib.Path):
    cols = booth_matrix(width, acc_rows)
    rows, inst, stats = dadda(cols, order)
    wires = [w for line in inst for w in _outs(line)]
    ports = [f"    input  wire [9:0]  pp{g},   // Booth partial product {g} (weight 4^{g}, bit 9 = inverted sign)"
             for g in range(5)]
    ports.append("    input  wire [4:0]  neg,   // Booth negate bits (+1 at column 2g)")
    for r in acc_rows:
        ports.append(f"    input  wire [{width - 1}:0] {(r + ','):<7s}// accumulator row")
    ports += [f"    output wire [{width - 1}:0] row_s, // reduced row 0 (to the carry-propagate adder)",
              f"    output wire [{width - 1}:0] row_c  // reduced row 1"]
    hdr = (f"// GENERATED by scripts/gen/gen_arith.py - do not edit by hand.\n"
           f"// {name}: Dadda reduction of the radix-4 Booth dot matrix"
           f"{' plus ' + ', '.join(acc_rows) if acc_rows else ''} to two {width}-bit rows.\n"
           f"// stages={stats['stages']}  FA={stats['fa']}  HA={stats['ha']}  "
           f"column heights in: max {max(stats['heights'][0])}  targets {stats['targets']}  input order: {order}\n")
    body = [hdr, f"module {name} (", "\n".join(ports), ");", ""]
    body += [f"    wire {w};" for w in wires]
    body.append("")
    body += [x + "\n" for x in inst]
    for r, rn in ((0, "row_s"), (1, "row_c")):
        body.append(f"    // {rn}: one bit per column, MSB first")
        body.append(f"    assign {rn} = {{")
        bits = list(reversed(rows[r]))
        body += [f"        {b}{',' if i < len(bits) - 1 else ''}  // column {width - 1 - i}" for i, b in enumerate(bits)]
        body.append("    };")
    body.append("")
    body.append("endmodule\n")
    (outdir / f"{name}.v").write_text("\n".join(body))
    return stats


def _outs(inst: str) -> list[str]:
    """Output nets (.s / .co) of one generated cell instance."""
    return re.findall(r"\.(?:s|co)\s*\((\w+)\)", inst)


# ---------------------------------------------------------------- prefix adders
def prefix_plan(width: int, arch: str) -> list[list[tuple[int, int]]]:
    """Levels of (i, j) prefix operations: node i absorbs node j (j's span ends just below i's)."""
    L = math.ceil(math.log2(width))
    levels = []
    if arch == "rc":
        return [[(i, i - 1)] for i in range(1, width)]
    if arch == "ks":
        for l in range(L):
            d = 1 << l
            levels.append([(i, i - d) for i in range(d, width)])
    elif arch == "sk":
        for l in range(L):
            blk = 1 << (l + 1)
            levels.append([(i, (i // blk) * blk + (blk >> 1) - 1)
                           for i in range(width) if (i % blk) >= (blk >> 1)])
    elif arch == "bk":
        for l in range(L):                      # up-sweep
            d = 1 << l
            levels.append([(i, i - d) for i in range(2 * d - 1, width, 2 * d)])
        for l in range(L - 2, -1, -1):          # down-sweep
            d = 1 << l
            levels.append([(i, i - d) for i in range(3 * d - 1, width, 2 * d)])
    elif arch == "hc":
        levels.append([(i, i - 1) for i in range(1, width, 2)])           # odd nodes pair up
        for l in range(1, L):                                            # Kogge-Stone on odd nodes
            d = 1 << l
            levels.append([(i, i - d) for i in range(1, width, 2) if i - d >= 0])
        levels.append([(i, i - 1) for i in range(2, width, 2)])           # fix up even nodes
    else:
        raise ValueError(arch)
    return [lv for lv in levels if lv]


def cpa_body(width: int, arch: str, indent: str) -> tuple[list[str], dict]:
    """Equations of one prefix architecture: g/p, prefix nodes, sum."""
    lo = list(range(width))            # lowest bit covered by node i
    gname = [f"g[{i}]" for i in range(width)]
    pname = [f"p[{i}]" for i in range(width)]
    lines, nodes = [], 0
    levels = prefix_plan(width, arch)
    for li, lv in enumerate(levels):
        upd = {}
        for i, j in lv:
            assert lo[i] == j + 1 or arch == "rc", (arch, li, i, j, lo[i])
            G, P = f"G{li}_{i}", f"P{li}_{i}"
            lines.append(f"{indent}wire {G} = {gname[i]} | ({pname[i]} & {gname[j]});")
            nodes += 1
            newp = None
            if lo[j] > 0:                       # P only needed while the span has not reached bit 0
                lines.append(f"{indent}wire {P} = {pname[i]} & {pname[j]};")
                newp = P
            upd[i] = (G, newp, lo[j])
        for i, (G, P, l) in upd.items():
            gname[i], pname[i], lo[i] = G, P, l
    assert all(l == 0 for l in lo), (arch, lo)
    lines.append(f"{indent}// carry into bit i = prefix generate of bits [i-1:0]")
    lines.append(f"{indent}assign s = p ^ {{")
    carries = ["1'b0"] + [gname[i] for i in range(width - 1)]
    rc = list(reversed(carries))
    lines += [f"{indent}    {c}{',' if k < len(rc) - 1 else ''}  // carry into bit {width - 1 - k}" for k, c in enumerate(rc)]
    lines.append(f"{indent}}};")
    return lines, {"levels": len(levels), "nodes": nodes}


def emit_cpa(width: int, name: str, outdir: pathlib.Path) -> dict:
    stats, blocks = {}, []
    for k, arch in enumerate(ARCHS):
        lines, st = cpa_body(width, arch, " " * 12)
        stats[arch] = st
        kw = "if" if k == 0 else "else if"
        cond = f"(ARCH == {k})" if k < len(ARCHS) - 1 else ""
        head = f"        {kw} {cond} begin : g_{arch}" if cond else f"        else begin : g_{arch}"
        blocks.append(f"{head}  // {ARCH_NAME[arch]}: {st['levels']} prefix levels, {st['nodes']} G nodes")
        blocks += lines
        blocks.append("        end")
    table = "\n".join(f"//   ARCH = {k} : {ARCH_NAME[a]:<12s} {stats[a]['levels']:2d} prefix levels, "
                      f"{stats[a]['nodes']:3d} G nodes" for k, a in enumerate(ARCHS))
    hdr = (f"// GENERATED by scripts/gen/gen_arith.py - do not edit by hand.\n"
           f"// {name}: {width}-bit carry-propagate adder s = x + y (carry-in 0, carry-out dropped),\n"
           f"// written as explicit generate/propagate prefix equations. Architecture by parameter:\n{table}\n")
    body = [hdr,
            f"module {name} #(",
            "    parameter integer ARCH = 2   // see table above",
            ") (",
            f"    input  wire [{width - 1}:0] x,",
            f"    input  wire [{width - 1}:0] y,",
            f"    output wire [{width - 1}:0] s",
            ");",
            "",
            f"    wire [{width - 1}:0] g = x & y;   // bit generate",
            f"    wire [{width - 1}:0] p = x ^ y;   // bit propagate",
            "",
            "    generate"]
    body += blocks
    body += ["    endgenerate", "", "endmodule", ""]
    (outdir / f"{name}.v").write_text("\n".join(body))
    return stats


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--order", default="arrival", choices=["arrival", "fifo"])
    ap.add_argument("--stats", default=str(OUT / "gen_stats.json"))
    a = ap.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    OUT_EXP.mkdir(parents=True, exist_ok=True)
    stats = {"trees": {}, "cpa": {}}
    stats["trees"]["sa_tree_mac"] = emit_tree("sa_tree_mac", 32, ["acc"], a.order, OUT)
    stats["trees"]["exp_tree_mul"] = emit_tree("exp_tree_mul", 18, [], a.order, OUT_EXP)
    stats["trees"]["exp_tree_csa"] = emit_tree("exp_tree_csa", 32, ["acc_s", "acc_c"], a.order, OUT_EXP)
    stats["cpa"]["sa_cpa32"] = emit_cpa(32, "sa_cpa32", OUT)
    stats["cpa"]["exp_cpa18"] = emit_cpa(18, "exp_cpa18", OUT_EXP)
    pathlib.Path(a.stats).write_text(json.dumps(stats, indent=1))
    for k, v in stats["trees"].items():
        print(f"{k:12s} stages={v['stages']} FA={v['fa']:3d} HA={v['ha']:2d} "
              f"max height {max(v['heights'][0])} -> targets {v['targets']}  est.delay={v['est_delay']}")
        for si, h in enumerate(v["heights"]):
            print(f"    after stage {si}: " if si else "    input        : ", " ".join(f"{x}" for x in reversed(h)))
    for k, v in stats["cpa"].items():
        for arch, st in v.items():
            print(f"{k:10s} {ARCH_NAME[arch]:12s} prefix levels={st['levels']:2d} G-nodes={st['nodes']}")


if __name__ == "__main__":
    main()
