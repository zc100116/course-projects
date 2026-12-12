"""cocotb tests for rtl/array/sa_top.v (spec v1.0, sec. 10).

Driver : streams tiles beat by beat (column k of A + row k of B), optionally with
         random bubbles, honouring in_ready (sampled once the inputs have settled).
Monitor: attributes every valid out_data[j] to (tile, row) by its output time; two
         tiles may drain interleaved on alternate cycles (odd distance between
         their last beats), each column still delivers a tile's rows in order.
Checks : every result against model/golden.py, and every output time against the
         spec 3.3 formula  t_out = t_L + 2 + 2i + j  (cycles after the edge that
         accepted the tile's last beat); every in_ready value against the exact
         collision rule (a last beat is refused iff it would end an even number
         d <= 2N-2 of cycles after an earlier last beat, spec 5.4).
"""
from __future__ import annotations

import os
import random

import cocotb
import numpy as np
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly, RisingEdge

from tbutil import MODES, WaveMarks, mode_name, now_ns  # noqa: I001  (sets sys.path)
import golden

# 10 ns for the functional regression; the power run sets SA_CLK_NS=1.2 (the
# implementation clock) so that the dumped switching activity is per real time
CLK_NS = float(os.environ.get("SA_CLK_NS", "10"))
ACC_W = 32


def chain_conflict(ends: list[int], t: int, n: int) -> bool:
    """True if a tile ending at cycle t would collide with one of the earlier ends."""
    return any(0 < t - e <= 2 * n - 2 and (t - e) % 2 == 0 for e in ends)


def model_ends(ks: list[int], n: int) -> list[int]:
    """Cycle of each tile's last beat for a bubble-free stream (greedy controller)."""
    ends: list[int] = []
    t = 0
    for k in ks:
        t += k
        while chain_conflict(ends, t, n):
            t += 1
        ends.append(t)
    return ends


class Tile:
    def __init__(self, a, b, sa: bool, sb: bool):
        self.a, self.b, self.sa, self.sb = a, b, sa, sb       # raw codes, A: N x K, B: K x N
        self.k = a.shape[1]
        self.expect = golden.to_unsigned(golden.matmul(a, b, sa, sb, ACC_W), ACC_W)
        self.t_last = None                                    # ns of the edge accepting the last beat
        self.seen: set[tuple[int, int]] = set()               # (i, j) already delivered


class Bench:
    def __init__(self, dut):
        self.dut = dut
        self.n = int(os.environ.get("SA_N", "8"))
        self.tiles: list[Tile] = []
        self.errors = 0
        self.timing_errors = 0
        self.results = 0
        self.stall_cycles = 0
        self.ctl_errors = 0
        self.last_accepts: list[float] = []

    # ------------------------------------------------------------------ setup
    async def reset(self):
        d = self.dut
        Clock(d.clk, CLK_NS, unit="ns").start()
        d.in_valid.value = 0
        d.in_last.value = 0
        d.in_a_signed.value = 0
        d.in_b_signed.value = 0
        d.in_a.value = 0
        d.in_b.value = 0
        d.rst_n.value = 0
        for _ in range(3):
            await RisingEdge(d.clk)
        await FallingEdge(d.clk)
        d.rst_n.value = 1
        cocotb.start_soon(self.monitor())

    # ------------------------------------------------------------------ driver
    @staticmethod
    def pack(vec) -> int:
        v = 0
        for i, x in enumerate(vec):
            v |= (int(x) & 0xFF) << (8 * i)
        return v

    async def send(self, tiles: list[Tile], bubble: float = 0.0, rng: random.Random | None = None):
        d = self.dut
        rng = rng or random.Random(0)
        for t in tiles:
            self.tiles.append(t)
            k = 0
            while k < t.k:
                await FallingEdge(d.clk)
                if bubble and rng.random() < bubble:
                    d.in_valid.value = 0
                    continue
                d.in_valid.value = 1
                d.in_last.value = int(k == t.k - 1)
                d.in_a_signed.value = int(t.sa)
                d.in_b_signed.value = int(t.sb)
                d.in_a.value = self.pack(t.a[:, k])
                d.in_b.value = self.pack(t.b[k, :])
                await ReadOnly()
                t_edge = round((now_ns() + CLK_NS / 2) / CLK_NS)
                last = k == t.k - 1
                ends = [round(x / CLK_NS) for x in self.last_accepts]
                want = not (last and chain_conflict(ends, t_edge, self.n))
                if int(d.in_ready.value) != int(want):
                    self.ctl_errors += 1
                    if self.ctl_errors < 10:
                        d._log.error("in_ready=%d at cycle %d (last=%d), the collision rule says %d",
                                     int(d.in_ready.value), t_edge, int(last), int(want))
                if int(d.in_ready.value):
                    if k == t.k - 1:
                        t.t_last = now_ns() + CLK_NS / 2          # the next rising edge
                        self.last_accepts.append(t.t_last)
                    k += 1
                else:
                    self.stall_cycles += 1
        await FallingEdge(d.clk)
        d.in_valid.value = 0
        d.in_last.value = 0

    # ------------------------------------------------------------------ monitor
    async def monitor(self):
        """Attribute every valid output by its time: C[i][j] of the tile whose last beat was
        accepted at t_L appears on column j right after edge t_L + 2 + 2i + j (spec 3.3).
        With odd distances between last beats two tiles drain at once, interleaved on
        alternate cycles, so the time is the only (and an exact) way to tell them apart.
        Exactly one candidate (tile, i) must match each valid output."""
        d = self.dut
        n = self.n
        while True:
            await RisingEdge(d.clk)
            await ReadOnly()
            ov = int(d.out_valid.value)
            if not ov:
                continue
            # decode only the valid columns: an idle column's data is a don't-care and
            # may be X in gate-level simulation (registers without reset)
            bits = str(d.out_data.value)            # MSB first
            t_now = now_ns()
            for j in range(n):
                if not (ov >> j) & 1:
                    continue
                cands = []
                for ti in range(max(0, len(self.tiles) - 8), len(self.tiles)):   # <= 2 tiles in flight
                    tile = self.tiles[ti]
                    if tile.t_last is None:
                        continue
                    lat = round((t_now - tile.t_last) / CLK_NS) - 2 - j
                    if lat >= 0 and lat % 2 == 0 and lat // 2 < n:
                        cands.append((ti, lat // 2))
                if len(cands) != 1:
                    self.timing_errors += 1
                    if self.timing_errors < 10:
                        d._log.error("column %d at %.1f ns: %d tiles match the output time %s",
                                     j, t_now, len(cands), cands)
                    continue
                ti, i = cands[0]
                tile = self.tiles[ti]
                if (i, j) in tile.seen:
                    self.timing_errors += 1
                    d._log.error("tile %d C[%d][%d] delivered twice", ti, i, j)
                    continue
                tile.seen.add((i, j))
                word = bits[len(bits) - 32 * (j + 1): len(bits) - 32 * j]
                if set(word) - {"0", "1"}:
                    self.errors += 1
                    d._log.error("column %d: valid result contains X/Z: %s", j, word)
                    continue
                got = int(word, 2)
                self.results += 1
                if got != int(tile.expect[i, j]):
                    self.errors += 1
                    if self.errors < 10:
                        d._log.error("tile %d C[%d][%d]: got %d expected %d", ti, i, j,
                                     golden.wrap(got, 32), golden.wrap(int(tile.expect[i, j]), 32))

    async def drain(self):
        """Wait until every expected result has come out (or time out)."""
        d = self.dut
        need = len(self.tiles) * self.n * self.n
        for _ in range(20 * self.n + 100):
            if self.results + self.errors >= need:
                break
            await RisingEdge(d.clk)
        for _ in range(4 * self.n):                      # make sure nothing extra comes out
            await RisingEdge(d.clk)

    def finish(self, name: str):
        d = self.dut
        need = len(self.tiles) * self.n * self.n
        missing = need - self.results
        d._log.info("%s: tiles=%d results=%d/%d value_errors=%d timing_errors=%d stall_cycles=%d "
                    "controller_errors=%d", name, len(self.tiles), self.results, need, self.errors,
                    self.timing_errors, self.stall_cycles, self.ctl_errors)
        assert self.errors == 0, f"{self.errors} wrong results"
        assert self.ctl_errors == 0, f"{self.ctl_errors} in_ready values off the collision rule"
        assert self.timing_errors == 0, f"{self.timing_errors} results off the spec timing"
        assert missing == 0, f"{missing} results missing"


def rand_tile(n: int, k: int, rng: np.random.Generator, sa: bool, sb: bool, corner: float = 0.1) -> Tile:
    return Tile(golden.rand_codes((n, k), rng, corner), golden.rand_codes((k, n), rng, corner), sa, sb)


# ====================================================================== tests
@cocotb.test()
async def t1_directed_single_tile(dut):
    """One 8x8x8 tile, small values, no bubbles: values and output timing."""
    b = Bench(dut)
    await b.reset()
    n = b.n
    a = np.arange(n * n).reshape(n, n) % 7          # small, easy to read in the waveform
    bm = (np.arange(n * n).reshape(n, n) * 3) % 5
    t0 = now_ns()
    await b.send([Tile(a, bm, False, False)])
    await b.drain()
    pe = "u_array.row[{}].col[{}].u_pe.{}"
    # figure 1: operands enter skewed (staircase) and PE(0,0) accumulates; ~20 cycles
    WaveMarks().add("sa_top_t1_inputs", t0 + 30, t0 + 250,
                    ["clk", "in_valid", "in_ready", "in_last",
                     pe.format(0, 0, "a_q:sdec"), pe.format(1, 0, "a_q:sdec"),
                     pe.format(2, 0, "a_q:sdec"), pe.format(3, 0, "a_q:sdec"),
                     pe.format(0, 0, "b_q:sdec"), pe.format(0, 1, "b_q:sdec"), pe.format(0, 2, "b_q:sdec"),
                     pe.format(0, 0, "v_q"), pe.format(0, 0, "l_q"),
                     pe.format(0, 0, "acc:sdec"), pe.format(1, 1, "acc:sdec")],
                    "inputs: row i of A reaches column 0 i cycles late (staircase), B likewise per column; "
                    "PE(0,0) accumulates 4, 10, 16, 20, 44", hier=4, width=1900)
    # figure 2: results leave the top of columns 0 and 1, one every 2 cycles; ~30 cycles
    WaveMarks().add("sa_top_t1_outputs", t0 + 100, t0 + 420,
                    ["clk", "in_last", pe.format(7, 7, "acc:sdec"), "out_valid:bin",
                     pe.format(0, 0, "sh:sdec"), pe.format(0, 0, "sh_v"),
                     pe.format(0, 1, "sh:sdec"), pe.format(0, 1, "sh_v"),
                     pe.format(1, 0, "sh:sdec"), pe.format(7, 0, "sh:sdec")],
                    "outputs: C[i][j] appears on column j at t_L+2+2i+j; the chain carries one result every "
                    "2 cycles", hier=4, width=2700)
    dut._log.info("C[0][:] = %s (matches numpy)", [int(x) for x in golden.matmul(a, bm, False, False)[0]])
    b.finish("t1_directed_single_tile")


@cocotb.test()
async def t2_modes_and_corners(dut):
    """All four signed/unsigned modes with extreme operands, K = 16."""
    b = Bench(dut)
    await b.reset()
    n, k = b.n, 16
    rng = np.random.default_rng(2)
    tiles = []
    for sa, sb in MODES:
        for fill in (0x80, 0xFF, 0x7F):
            tiles.append(Tile(np.full((n, k), fill), np.full((k, n), fill), sa, sb))
        tiles.append(rand_tile(n, k, rng, sa, sb, corner=0.5))
    await b.send(tiles)
    await b.drain()
    for t in tiles[0::4]:                                  # the fill-0x80 tile of each mode
        dut._log.info("mode %s, all operands 0x80, K=%d -> C[0][0] = %d", mode_name(t.sa, t.sb), k,
                      golden.wrap(int(t.expect[0, 0]), 32))
    b.finish("t2_modes_and_corners")


@cocotb.test()
async def t3_random_stream(dut):
    """150 back-to-back tiles, random K in [1, 48], random modes, 20% input bubbles."""
    b = Bench(dut)
    await b.reset()
    rng = np.random.default_rng(3)
    prng = random.Random(3)
    tiles = [rand_tile(b.n, int(rng.integers(1, 49)), rng, *MODES[int(rng.integers(4))]) for _ in range(150)]
    await b.send(tiles, bubble=0.2, rng=prng)
    await b.drain()
    gaps = (np.diff(b.last_accepts) / CLK_NS).astype(int)
    odd_short = int(((gaps < 2 * b.n - 1) & (gaps % 2 == 1)).sum())
    dut._log.info("distances between last beats: min %d, %d of %d below 2N-1 (all odd)",
                  int(gaps.min()), odd_short, len(gaps))
    b.finish("t3_random_stream")


@cocotb.test()
async def t4_backpressure(dut):
    """Short tiles (K = 1..4) back to back: in_ready follows the collision rule exactly."""
    b = Bench(dut)
    await b.reset()
    rng = np.random.default_rng(4)
    tiles = [rand_tile(b.n, k, rng, True, True) for k in (1, 2, 3, 4) * 4]
    t0 = now_ns()
    await b.send(tiles)
    await b.drain()
    gaps = (np.diff(b.last_accepts) / CLK_NS).astype(int)
    want = np.diff(model_ends([t.k for t in tiles], b.n))
    dut._log.info("distances between last beats: %s (model %s)", [int(g) for g in gaps], [int(g) for g in want])
    assert (gaps == want).all()
    pe = "u_array.row[{}].col[{}].u_pe.{}"
    # ~2 periods of 2N-1 cycles: in_ready drops on each early last beat
    WaveMarks().add("sa_top_backpressure", t0 + 20, t0 + 20 + 2 * (2 * b.n - 1) * CLK_NS + 40,
                    ["clk", "in_valid", "in_ready", "in_last",
                     pe.format(0, 0, "l_q"), pe.format(7, 0, "l_q"),
                     "out_valid:bin",
                     pe.format(7, 0, "sh_v"), pe.format(4, 0, "sh_v"), pe.format(1, 0, "sh_v"),
                     pe.format(0, 0, "sh_v")],
                    "K = 1..4 tiles back to back: in_ready drops while the last beat would end an even "
                    "distance <= 2N-2 after an earlier tile; the valid bits walk up the result chain", hier=4, width=2700)
    b.finish("t4_backpressure")


@cocotb.test()
async def t5_tiled_gemm(dut):
    """A full 40 x 24 @ 24 x 56 signed GEMM computed tile by tile (5 x 7 tiles)."""
    b = Bench(dut)
    await b.reset()
    n = b.n
    rng = np.random.default_rng(5)
    M, K, Nn = 40, 24, 56
    A = golden.rand_codes((M, K), rng, 0.05)
    B = golden.rand_codes((K, Nn), rng, 0.05)
    tiles = [Tile(A[mi:mi + n, :], B[:, nj:nj + n], True, True)
             for mi in range(0, M, n) for nj in range(0, Nn, n)]
    await b.send(tiles)
    await b.drain()
    C = np.zeros((M, Nn), dtype=np.int64)
    for idx, t in enumerate(tiles):                      # results already checked per tile;
        mi, nj = divmod(idx, Nn // n)                    # assemble the full matrix as well
        C[mi * n:(mi + 1) * n, nj * n:(nj + 1) * n] = golden.wrap(t.expect, 32)
    ref = golden.matmul(A, B, True, True)
    assert (C == ref).all()
    dut._log.info("GEMM %dx%d @ %dx%d = %dx%d via %d tiles: all %d results match numpy; C[0][:4] = %s",
                  M, K, K, Nn, M, Nn, len(tiles), M * Nn, [int(x) for x in ref[0, :4]])
    b.finish("t5_tiled_gemm")


@cocotb.test()
async def t6_long_accumulation(dut):
    """K = 33025, UU 255*255: the largest K that cannot overflow (spec 3.2 rule 6)."""
    b = Bench(dut)
    await b.reset()
    n, k = b.n, 33025
    t = Tile(np.full((n, k), 0xFF), np.full((k, n), 0xFF), False, False)
    await b.send([t])
    await b.drain()
    dut._log.info("K=%d: C[0][0] = %d = 65025*K (2^31-1 = %d)", k, golden.wrap(int(t.expect[0, 0]), 32), 2**31 - 1)
    assert golden.wrap(int(t.expect[0, 0]), 32) == 65025 * k
    b.finish("t6_long_accumulation")


@cocotb.test()
async def t7_small_k_throughput(dut):
    """Bubble-free streams of K = 2..2N-2 tiles: the distances between last beats must equal
    the greedy collision-rule model (odd distances below 2N-1 are used)."""
    b = Bench(dut)
    await b.reset()
    n = b.n
    rng = np.random.default_rng(7)
    ks = [k for k in range(2, 2 * n - 1) for _ in range(6)]
    tiles = [rand_tile(n, k, rng, *MODES[int(rng.integers(4))]) for k in ks]
    await b.send(tiles)
    await b.drain()
    gaps = (np.diff(b.last_accepts) / CLK_NS).astype(int)
    want = np.diff(model_ends(ks, n))
    assert (gaps == want).all(), f"gaps {list(gaps)} != model {list(want)}"
    for k in sorted(set(ks)):
        e = model_ends([k] * 64, n)                       # long uniform stream: steady state
        avg = (e[-1] - e[31]) / 32
        g = [int(x) for x, kk in zip(gaps, ks[1:]) if kk == k]
        dut._log.info("K=%2d: distances %s, steady-state utilization %.1f%% (fixed 2N-1 rule: %.1f%%)",
                      k, g, 100 * k / avg, 100 * k / max(k, 2 * n - 1))
    b.finish("t7_small_k_throughput")


@cocotb.test()
async def p1_power_workload(dut):
    """Power workload: 40 random full-range signed 8x16x8 tiles back to back (K >= 2N-1,
    so the array never stalls). Run alone on the routed netlist with SA_CLK_NS=1.2 and a
    waveform dump; the switching activity then feeds OpenSTA report_power."""
    b = Bench(dut)
    await b.reset()
    n = b.n
    rng = np.random.default_rng(2026)
    tiles = [rand_tile(n, 2 * n, rng, True, True) for _ in range(40)]
    t0 = now_ns()
    await b.send(tiles)
    t1 = now_ns()
    await b.drain()
    busy = len(tiles) * 2 * n
    dut._log.info("power workload: %d tiles x K=%d = %d busy cycles; streaming %.1f..%.1f ns, end %.1f ns "
                  "(clock %.2f ns)", len(tiles), 2 * n, busy, t0, t1, now_ns(), CLK_NS)
    b.finish("p1_power_workload")
