"""cocotb tests for rtl/ref/mac_ref.v (behavioral reference MAC).

The checker is a cycle model of the RTL registers; every cycle the DUT
accumulator is compared with it. Expected values come from model/golden.py.
"""
from __future__ import annotations

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly, RisingEdge

from tbutil import MODES, WaveMarks, mode_name, now_ns  # noqa: I001  (sets sys.path)
import golden

ACC_W = 32
MASK = (1 << ACC_W) - 1
CLK_NS = 10


class MacModel:
    """Cycle model: input register stage, then accumulator update."""

    def __init__(self) -> None:
        self.r = dict(a=0, b=0, sa=False, sb=False, en=0, clr=0)
        self.acc = 0

    def edge(self, inp: dict) -> None:
        r = self.r
        if r["en"]:
            p = int(golden.decode8(r["a"], r["sa"])) * int(golden.decode8(r["b"], r["sb"]))
            self.acc = ((0 if r["clr"] else self.acc) + p) & MASK
        self.r = dict(inp)


def drive(dut, inp: dict) -> None:
    dut.a.value = inp["a"]
    dut.b.value = inp["b"]
    dut.a_signed.value = int(inp["sa"])
    dut.b_signed.value = int(inp["sb"])
    dut.en.value = inp["en"]
    dut.clr.value = inp["clr"]


IDLE = dict(a=0, b=0, sa=False, sb=False, en=0, clr=0)


async def reset(dut) -> MacModel:
    Clock(dut.clk, CLK_NS, unit="ns").start()
    drive(dut, IDLE)
    dut.rst_n.value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst_n.value = 1
    return MacModel()


async def step(dut, model: MacModel, inp: dict) -> bool:
    """Drive inp on the falling edge, advance one rising edge, compare."""
    await FallingEdge(dut.clk)
    drive(dut, inp)
    await RisingEdge(dut.clk)
    model.edge(inp)
    await ReadOnly()
    got = dut.acc.value.to_unsigned()
    if got != model.acc:
        dut._log.error("t=%.0fns acc mismatch: got %d expected %d",
                       now_ns(), golden.wrap(got, ACC_W), golden.wrap(model.acc, ACC_W))
        return False
    return True


@cocotb.test()
async def t1_directed_corners(dut):
    """Corner operands in all four signed/unsigned modes; short sums per mode."""
    model = await reset(dut)
    t0 = now_ns()
    bad = 0
    corners = [(0x7F, 0x7F), (0x80, 0x80), (0xFF, 0xFF), (0x80, 0xFF), (0x01, 0x80), (0x00, 0xFF)]
    for sa, sb in MODES:
        for i, (a, b) in enumerate(corners):
            ok = await step(dut, model, dict(a=a, b=b, sa=sa, sb=sb, en=1, clr=int(i == 0)))
            bad += not ok
        await step(dut, model, dict(IDLE, sa=sa, sb=sb))   # bubble: en=0 holds acc
        await step(dut, model, dict(IDLE, sa=sa, sb=sb))   # let the last sum settle
        dut._log.info("mode %s: sum of %d corner products = %d",
                      mode_name(sa, sb), len(corners), int(golden.wrap(model.acc, ACC_W)))
    WaveMarks().add("mac_ref_corners", t0, now_ns(),
                    ["clk", "rst_n", "en", "clr", "a_signed", "b_signed", "a:hex", "b:hex", "ra:sdec", "rb:sdec", "acc:sdec"],
                    "corner operands in UU/US/SU/SS modes")
    assert bad == 0, f"{bad} mismatches"


@cocotb.test()
async def t2_random_stream(dut):
    """Random operands / modes / en / clr for many cycles, checked every cycle."""
    model = await reset(dut)
    rng = random.Random(cocotb.RANDOM_SEED)
    n_cycles, bad = 20000, 0
    per_mode = {mode_name(*m): 0 for m in MODES}
    for _ in range(n_cycles):
        sa, sb = rng.choice(MODES)
        inp = dict(a=rng.choice(golden.INT8_CORNERS) if rng.random() < 0.1 else rng.randrange(256),
                   b=rng.choice(golden.INT8_CORNERS) if rng.random() < 0.1 else rng.randrange(256),
                   sa=sa, sb=sb, en=int(rng.random() < 0.9), clr=int(rng.random() < 0.05))
        per_mode[mode_name(sa, sb)] += inp["en"]
        bad += not await step(dut, model, inp)
    dut._log.info("random stream: %d cycles, accumulated products per mode %s, mismatches %d",
                  n_cycles, per_mode, bad)
    assert bad == 0, f"{bad} mismatches"


@cocotb.test()
async def t3_long_accumulation(dut):
    """Long same-sign accumulation drives the accumulator close to its range limit."""
    model = await reset(dut)
    bad = 0
    n = 33025                          # max K that cannot overflow in UU mode (see spec)
    for i in range(n):
        bad += not await step(dut, model, dict(a=0xFF, b=0xFF, sa=False, sb=False, en=1, clr=int(i == 0)))
    for _ in range(2):
        bad += not await step(dut, model, IDLE)
    dut._log.info("UU 255*255 x %d = %d (2^31-1 = %d), mismatches %d",
                  n, int(golden.wrap(model.acc, ACC_W)), 2**31 - 1, bad)
    assert golden.wrap(model.acc, ACC_W) == 65025 * n
    assert bad == 0
