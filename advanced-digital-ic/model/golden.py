"""Bit-accurate golden model for the INT8 systolic-array GEMM project.

All hardware results are checked against this module. Operands are handled as
raw 8-bit codes (0..255) plus a signed/unsigned mode flag, exactly as the
hardware sees them; accumulation wraps modulo 2**acc_w like the RTL does.
"""
from __future__ import annotations

import numpy as np

INT8_CORNERS = [0x00, 0x01, 0x7F, 0x80, 0x81, 0xFE, 0xFF]  # 0, 1, 127, -128/128, ...


def decode8(code, signed: bool) -> np.ndarray:
    """Raw 8-bit code(s) -> integer value(s) under the given mode."""
    x = np.asarray(code, dtype=np.int64) & 0xFF
    return np.where(x >= 128, x - 256, x) if signed else x


def wrap(x, bits: int) -> np.ndarray:
    """Two's-complement wrap to `bits` bits, returned as a signed int64."""
    x = np.asarray(x, dtype=np.int64)
    m = 1 << bits
    x = x & (m - 1)
    return np.where(x >= (m >> 1), x - m, x)


def to_unsigned(x, bits: int) -> np.ndarray:
    return np.asarray(x, dtype=np.int64) & ((1 << bits) - 1)


def matmul(a_codes, b_codes, a_signed: bool, b_signed: bool, acc_w: int = 32) -> np.ndarray:
    """C = A(MxK) @ B(KxN) with INT8 operands and acc_w-bit wrapping accumulation."""
    a = decode8(a_codes, a_signed)
    b = decode8(b_codes, b_signed)
    return wrap(a @ b, acc_w)  # int64 is exact here (|sum| < 2**63), then wrap


def mac_stream(a_codes, b_codes, a_signed: bool, b_signed: bool, acc_w: int = 32) -> np.ndarray:
    """Running accumulation of a*b, element by element (acc after each step)."""
    prods = decode8(a_codes, a_signed) * decode8(b_codes, b_signed)
    return wrap(np.cumsum(prods), acc_w)


def rand_codes(shape, rng: np.random.Generator, corner_frac: float = 0.0) -> np.ndarray:
    """Random raw 8-bit codes; optionally mix in a fraction of corner values."""
    x = rng.integers(0, 256, size=shape, dtype=np.int64)
    if corner_frac > 0:
        mask = rng.random(size=shape) < corner_frac
        x[mask] = rng.choice(INT8_CORNERS, size=int(mask.sum()))
    return x


def _self_test() -> None:
    assert decode8(0x80, True) == -128 and decode8(0x80, False) == 128
    assert wrap(2**31, 32) == -(2**31)
    # extreme products for each mode
    assert decode8(0xFF, False) * decode8(0xFF, False) == 65025
    assert decode8(0x80, True) * decode8(0xFF, False) == -32640
    assert decode8(0x80, True) * decode8(0x80, True) == 16384
    rng = np.random.default_rng(0)
    a, b = rand_codes((8, 20), rng), rand_codes((20, 8), rng)
    for sa in (False, True):
        for sb in (False, True):
            ref = np.array([[sum(int(decode8(a[i, k], sa)) * int(decode8(b[k, j], sb)) for k in range(20))
                             for j in range(8)] for i in range(8)])
            assert (matmul(a, b, sa, sb) == ref).all()
    print("golden model self-test: PASS")


if __name__ == "__main__":
    _self_test()
