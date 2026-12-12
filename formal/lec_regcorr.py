#!/usr/bin/env python3
"""Combinational equivalence check with register correspondence (how commercial LEC
tools work), built from two AIGER files written by Yosys.

    lec_regcorr.py GOLD.aag GOLD.map GATE.aag GATE.map OUT.aig OUT_points.txt

1. Registers are paired by name. The netlist keeps the RTL register names in its
   flip-flop instance names (u_array.row[1].col[3].u_pe.acc[26]$_DFFE_PN0P_), and the
   liberty cell model adds .IQ / ._0_; both suffixes are stripped.
2. Each register pair gets ONE shared variable for its current state (a cut point).
   Compare points: the next-state functions of every pair, and every primary output.
   If all compare points are equal for every input and every state, then (starting
   from corresponding states) the two designs stay equal forever.
3. Registers present on one side only - the synthesis merged registers that always
   hold the same value (e.g. the valid/last bits of PEs on one anti-diagonal) - are
   paired with a register that has the same simulated value sequence, and that
   pairing is proven like any other: its next-state function must equal the
   representative's. A wrong pairing therefore shows up as a failing compare point.
4. The result is one combinational miter (one output per compare point), written as
   binary AIGER for ABC (&cec -m). OUT_points.txt names every output.
"""
from __future__ import annotations

import random
import re
import sys


# ------------------------------------------------------------------ AIGER input
def read_aag(path: str):
    with open(path) as f:
        hdr = f.readline().split()
        assert hdr[0] == "aag", path
        M, I, L, O, A = map(int, hdr[1:6])
        ins = [int(f.readline()) for _ in range(I)]
        lat = []
        for _ in range(L):
            p = f.readline().split()
            lat.append((int(p[0]), int(p[1])))
        outs = [int(f.readline()) for _ in range(O)]
        ands = []
        for _ in range(A):
            a, b, c = map(int, f.readline().split())
            ands.append((a, b, c))
    return ins, lat, outs, ands


def read_map(path: str):
    """Yosys write_aiger -map: '<kind> <index> <bit> <wire name>', one line per alias.
    Returns {kind: {index: [key, ...]}} with key = name[bit] (or name for 1-bit wires)."""
    rows = []
    width: dict[tuple[str, str], int] = {}
    for line in open(path):
        p = line.split(maxsplit=3)
        if len(p) < 4 or p[0] not in ("input", "output", "latch"):
            continue
        kind, idx, bit, name = p[0], int(p[1]), int(p[2]), p[3].strip()
        rows.append((kind, idx, bit, name))
        width[(kind, name)] = max(width.get((kind, name), 0), bit + 1)
    out = {"input": {}, "output": {}, "latch": {}}
    for kind, idx, bit, name in rows:
        key = f"{name}[{bit}]" if width[(kind, name)] > 1 else name
        out[kind].setdefault(idx, []).append(key)
    return out


FF_ALIAS = re.compile(r"^\\?(.*)\$_[A-Z0-9_]+_\.(IQ|_\d+_)$")


def gate_reg_name(aliases: list[str]) -> str | None:
    """The netlist latch is the storage reg inside a flip-flop instance named after
    the RTL register: '<rtl name>$_DFFE_PN0P_.IQ'."""
    for a in aliases:
        m = FF_ALIAS.match(a)
        if m:
            return m.group(1)
    return None


# ------------------------------------------------------------------ simulation
def simulate(ins, lat, ands, in_names, cycles=96, seed=1):
    """64 random runs in parallel; returns one signature (int) per latch index."""
    rnd = random.Random(seed)
    mask = (1 << 64) - 1
    val = {0: 0}
    state = [0] * len(lat)
    sig = [0] * len(lat)
    order = ands
    for t in range(cycles):
        for k, lit in enumerate(ins):
            n = in_names.get(k, "")
            if n == "rst_n":
                v = 0 if t < 2 else mask
            else:
                v = rnd.getrandbits(64)
            val[lit >> 1] = v
        for k, (lit, _) in enumerate(lat):
            val[lit >> 1] = state[k]
        for a, b, c in order:
            vb = val[b >> 1] ^ (mask if b & 1 else 0)
            vc = val[c >> 1] ^ (mask if c & 1 else 0)
            val[a >> 1] = vb & vc
        nxt = []
        for k, (_, n) in enumerate(lat):
            nxt.append(val[n >> 1] ^ (mask if n & 1 else 0))
        state = nxt
        for k in range(len(lat)):
            sig[k] = (sig[k] << 64) | state[k]
    return sig


# ------------------------------------------------------------------ AIG builder
class Builder:
    def __init__(self):
        self.n_in = 0
        self.in_names: list[str] = []
        self.ands: list[tuple[int, int, int]] = []
        self.hash: dict[tuple[int, int], int] = {}
        self.pending_inputs = True

    def new_input(self, name: str) -> int:
        assert self.pending_inputs
        self.n_in += 1
        self.in_names.append(name)
        return 2 * self.n_in

    def AND(self, a: int, b: int) -> int:
        self.pending_inputs = False
        if a == 0 or b == 0 or a == (b ^ 1):
            return 0
        if a == 1:
            return b
        if b == 1 or a == b:
            return a
        if a < b:
            a, b = b, a
        k = (a, b)
        if k in self.hash:
            return self.hash[k]
        lhs = 2 * (self.n_in + len(self.ands) + 1)
        self.ands.append((lhs, a, b))
        self.hash[k] = lhs
        return lhs

    def XOR(self, a: int, b: int) -> int:
        return self.AND(self.AND(a, b ^ 1) ^ 1, self.AND(a ^ 1, b) ^ 1) ^ 1

    def write_aig(self, path: str, outs: list[int]) -> None:
        def enc(x: int) -> bytes:
            r = bytearray()
            while x & ~0x7F:
                r.append((x & 0x7F) | 0x80)
                x >>= 7
            r.append(x)
            return bytes(r)
        M = self.n_in + len(self.ands)
        with open(path, "wb") as f:
            f.write(f"aig {M} {self.n_in} 0 {len(outs)} {len(self.ands)}\n".encode())
            for o in outs:
                f.write(f"{o}\n".encode())
            for lhs, a, b in self.ands:
                f.write(enc(lhs - a) + enc(a - b))


def copy_design(bld: Builder, ins, lat, ands, in_lits: dict[int, int], lat_lits: dict[int, int]):
    """Instantiate an AIG in the builder; returns a function mapping source literals."""
    lit = {0: 0}
    for k, l in enumerate(ins):
        lit[l >> 1] = in_lits[k]
    for k, (l, _) in enumerate(lat):
        lit[l >> 1] = lat_lits[k]
    for a, b, c in ands:
        lb = lit[b >> 1] ^ (b & 1)
        lc = lit[c >> 1] ^ (c & 1)
        lit[a >> 1] = bld.AND(lb, lc)
    return lambda x: lit[x >> 1] ^ (x & 1)


def main() -> int:
    g_aag, g_map, n_aag, n_map, out_aig, out_pts = sys.argv[1:7]
    G = read_aag(g_aag)
    N = read_aag(n_aag)
    gm, nm = read_map(g_map), read_map(n_map)

    # gate latch -> RTL register name (None: unnamed, e.g. the QN copy in a cell model);
    # gold latch <- every alias name it has
    n_name = {i: gate_reg_name(nm["latch"].get(i, [])) for i in range(len(N[1]))}
    g_alias = {}
    for i, al in gm["latch"].items():
        for a in al:
            g_alias.setdefault(a, i)
    n_by: dict[str, list[int]] = {}
    for i, n in n_name.items():
        if n is not None and n in g_alias:
            n_by.setdefault(n, []).append(i)
    matched = sorted(n_by)
    g_used = {g_alias[n] for n in matched}
    g_only = [i for i in range(len(G[1])) if i not in g_used]
    n_only = [k for k in range(len(N[1])) if not (n_name[k] is not None and n_name[k] in g_alias)]
    print(f"registers: gold {len(G[1])} latches, gate {len(N[1])} latches; matched by name: "
          f"{len(matched)} registers; one-sided latches: gold {len(g_only)}, gate {len(n_only)} "
          f"(merged registers, or the QN copy inside a liberty cell model)")

    # pair one-sided latches by simulated value sequence; every pairing is proven below
    rep_g: dict[int, str] = {}
    rep_n: dict[int, str] = {}
    for side, (D, mp, only, rep, idx_of) in {
            "gold": (G, gm, g_only, rep_g, lambda n: g_alias[n]),
            "gate": (N, nm, n_only, rep_n, lambda n: n_by[n][0])}.items():
        if not only:
            continue
        sig = simulate(D[0], D[1], D[3], {k: v[0] for k, v in mp["input"].items()})
        # a delay register: its next state depends on exactly one register (plus inputs
        # such as the reset, which async2sync folds into every reset flop)
        lat_var = {lit >> 1 for lit, _ in D[1]}
        adef = {x >> 1: (y >> 1, z >> 1) for x, y, z in D[3]}

        def delay(k: int) -> bool:
            seen, st, regs = set(), [D[1][k][1] >> 1], set()
            while st and len(regs) < 2 and len(seen) < 64:
                v = st.pop()
                if v in seen or v == 0:
                    continue
                seen.add(v)
                if v in lat_var:
                    regs.add(v)
                elif v in adef:
                    st += adef[v]
            return len(regs) == 1 and not st
        by_sig: dict[int, list[str]] = {}
        for n in matched:
            by_sig.setdefault(sig[idx_of(n)], []).append(n)
        for i in only:
            cands = by_sig.get(sig[i], [])
            own = [a for a in mp["latch"].get(i, [])]
            base = {re.sub(r"\[\d+\]$", "", a).rsplit(".", 1)[-1] for a in own}
            same = [c for c in cands if re.sub(r"\[\d+\]$", "", c).rsplit(".", 1)[-1] in base]
            # registers that are equal in every reachable state but built differently (a delay
            # vs. a logic function of other registers) need not be equal inductively, so a
            # merged delay register is paired with a delay register when one is available
            kind = [c for c in cands if delay(idx_of(c)) == delay(i)]
            r = (same or kind or cands or [None])[0]
            if r is None:
                print(f"  {side} latch {i} {mp['latch'].get(i, ['(unnamed)'])[:2]}: no register with the same behaviour")
                return 2
            rep[i] = r
    print(f"one-sided latches paired by simulation: gold {len(rep_g)}, gate {len(rep_n)} "
          f"(each pairing is a compare point)")
    for i, r in list(rep_g.items())[:3]:
        print(f"  e.g. gold {gm['latch'][i][0]} == {r}")

    bld = Builder()
    gin = {k: v[0] for k, v in gm["input"].items()}
    nin = {k: v[0] for k, v in nm["input"].items()}
    only_g, only_n = sorted(set(gin.values()) - set(nin.values())), sorted(set(nin.values()) - set(gin.values()))
    if only_g or only_n:
        print(f"inputs on one side only: gold {only_g[:5]} ({len(only_g)}), gate {only_n[:5]} ({len(only_n)})")
    pi = {}
    for n in list(gin.values()) + list(nin.values()):
        if n not in pi:
            pi[n] = bld.new_input("in:" + n)
    cut_g = {g_alias[n]: bld.new_input("reg:" + n) for n in matched}      # gold latch -> var
    var_of = {n: cut_g[g_alias[n]] for n in matched}
    for i, r in rep_g.items():
        cut_g[i] = var_of[r]
    cut_n = {k: var_of[n] for n, ks in n_by.items() for k in ks}
    for k, r in rep_n.items():
        cut_n[k] = var_of[r]

    gf = copy_design(bld, G[0], G[1], G[3], {k: pi[gin[k]] for k in range(len(G[0]))}, cut_g)
    nf = copy_design(bld, N[0], N[1], N[3], {k: pi[nin[k]] for k in range(len(N[0]))}, cut_n)

    outs, names = [], []
    g_next = lambda n: gf(G[1][g_alias[n]][1])
    for n in matched:
        for k in n_by[n]:                                   # every copy in the cell model
            outs.append(bld.XOR(g_next(n), nf(N[1][k][1])))
            names.append(f"next-state {n}" + ("" if len(n_by[n]) == 1 else f" (gate latch {k})"))
    for i, r in rep_g.items():
        outs.append(bld.XOR(gf(G[1][i][1]), g_next(r)))
        names.append(f"merged register {gm['latch'][i][0]} == {r}")
    for k, r in rep_n.items():
        outs.append(bld.XOR(nf(N[1][k][1]), g_next(r)))
        names.append(f"gate latch {k} {nm['latch'].get(k, ['(unnamed)'])[0]} == {r}")
    g_out = {v[0]: k for k, v in gm["output"].items()}
    n_out = {v[0]: k for k, v in nm["output"].items()}
    if set(g_out) != set(n_out):
        print("output ports differ:", sorted(set(g_out) ^ set(n_out))[:10])
        return 2
    for n in sorted(g_out):
        outs.append(bld.XOR(gf(G[2][g_out[n]]), nf(N[2][n_out[n]])))
        names.append(f"output {n}")

    bld.write_aig(out_aig, outs)
    with open(out_pts, "w") as f:
        for i, n in enumerate(names):
            f.write(f"{i} {n}\n")
    with open(out_pts.replace("_points.txt", "_inputs.txt"), "w") as f:   # for counterexamples
        for i, n in enumerate(bld.in_names):
            f.write(f"{i} {n}\n")
    n_const = sum(1 for o in outs if o == 0)
    print(f"compare points: {len(outs)} ({n_const} already identical by structural hashing); "
          f"miter: {bld.n_in} inputs, {len(bld.ands)} AND nodes")
    return 0


if __name__ == "__main__":
    sys.exit(main())
