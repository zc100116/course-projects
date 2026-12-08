#!/usr/bin/env python3
# Spec sec. 5.4 check: the "no collision" rule of the upward result chain vs a cycle model.
# Cycle model of one column's upward shadow chain: does every result exit intact?
import itertools, random
def run(N, gaps):
    L = [0]
    for g in gaps: L.append(L[-1] + g)
    loads = {}                                   # time -> list of (row, tag)
    for t, lt in enumerate(L):
        for i in range(N): loads.setdefault(lt + i, []).append((i, (t, i)))
    sh = [None] * N; out = []
    for tau in range(L[-1] + 3 * N + 2):
        new = sh[1:] + [None]                    # shift up every cycle
        for r, tag in loads.get(tau, []):
            if new[r] is not None and r < N - 1 and sh[r + 1] is not None:
                return False                     # load overwrites a value moving through
            new[r] = tag
        if sh[0] is not None: out.append(sh[0])  # value leaving the top this cycle
        sh = new
    return sorted(out) == sorted((t, i) for t in range(len(L)) for i in range(N))
def base_ok(N, g): return g >= 2 * N - 1
def v2_ok(N, gaps):
    L = list(itertools.accumulate([0] + gaps))
    return all(((d % 2 == 1) or d > 2 * N - 2) for a, b in itertools.combinations(L, 2) for d in [b - a])
bad = 0
for N in range(2, 17):
    for g in range(1, 4 * N):                    # constant gaps, 4 tiles
        sim = run(N, [g] * 3)
        bad += sim != v2_ok(N, [g] * 3)          # the pairwise rule must predict the model exactly
        if base_ok(N, g): bad += not sim
    rng = random.Random(N)
    for _ in range(300):                         # random variable gaps
        gaps = [rng.randint(1, 3 * N) for _ in range(5)]
        sim = run(N, gaps)
        bad += sim != v2_ok(N, gaps)
        if all(base_ok(N, g) for g in gaps): bad += not sim
print("N=2..16: disagreements between proof and cycle model:", bad)
print("examples N=8: gap 15 ->", run(8, [15]*3), "| gap 14 ->", run(8, [14]*3), "| gap 9 ->", run(8, [9]*3), "| gap 16 ->", run(8,[16]*3))
