#!/usr/bin/env python3
"""Fold integrated clock gates back into flip-flop enables (for equivalence checking),
and name the storage flop of every flattened liberty cell.

    icg_fold.py IN.json OUT.json

IN is a flattened Yosys JSON netlist. Every ICG cell (CLKGATE_X*: GCK = CK & E latched
while CK is low; CLKGATETST_X*: enable E | SE) is removed, and every flip-flop clocked
by its GCK is rewritten to an enable flip-flop clocked by CK with enable E.

This is the standard clock-gating treatment of a combinational equivalence checker:
with the ICG timing checks met (static timing), a flop on GCK loads D exactly on the
CK edges where E was 1 and holds otherwise, i.e. it is an enable flop on CK.
The same transformation is applied to both sides (RTL and netlist), so the register
correspondence and the compare points are unchanged.
"""
from __future__ import annotations

import json
import re
import sys

ICG_PREFIX = ("CLKGATE_X", "CLKGATETST_X")

# flip-flop type -> (enable type, clock port, enable port, extra parameters)
FF_MAP = {
    "$dff":       ("$dffe", "CLK", "EN", {"EN_POLARITY": "1"}),
    "$adff":      ("$adffe", "CLK", "EN", {"EN_POLARITY": "1"}),
    "$_DFF_P_":   ("$_DFFE_PP_", "C", "E", {}),
    "$_DFF_PN0_": ("$_DFFE_PN0P_", "C", "E", {}),
    "$_DFF_PN1_": ("$_DFFE_PN1P_", "C", "E", {}),
    "$_DFF_PP0_": ("$_DFFE_PP0P_", "C", "E", {}),
    "$_DFF_PP1_": ("$_DFFE_PP1P_", "C", "E", {}),
}


CELL_FF = re.compile(r"^\$flatten\\(.*)\.\$auto\$liberty\.cc:\d+:create_ff\$\d+$")


def name_cell_flops(design) -> None:
    """Give the storage flop of each flattened liberty cell a public name <instance>.IQ.

    A liberty flip-flop model holds two copies of the state (IQ, and the copy that
    drives QN). When a netlist flop uses only QN, the IQ copy is removed as unused and
    the surviving copy keeps an auto-generated net name, which write_aiger does not
    list; the register would then be anonymous. Every copy stores the same value, so
    the name IQ is correct for whichever one survives (opt_merge folds duplicates)."""
    for mod in design["modules"].values():
        nets = mod.get("netnames", {})
        named = {b for n, w in nets.items() if not n.startswith("$") for b in w["bits"]}
        used = set(nets)
        for cname, c in mod.get("cells", {}).items():
            m = CELL_FF.match(cname)
            q = c["connections"].get("Q")
            if not m or not q or q[0] in named:
                continue
            k, name = 0, f"{m.group(1)}.IQ"
            while name in used:
                k += 1
                name = f"{m.group(1)}._{k}_"
            nets[name] = {"hide_name": 0, "bits": [q[0]], "attributes": {}}
            used.add(name)
            named.add(q[0])


def main() -> None:
    src, dst = sys.argv[1], sys.argv[2]
    design = json.load(open(src))
    total_icg = total_ff = 0
    for mname, mod in design["modules"].items():
        cells = mod.get("cells", {})
        icgs = {n: c for n, c in cells.items() if c["type"].startswith(ICG_PREFIX)}
        if not icgs:
            continue
        next_bit = 1 + max((b for net in mod.get("netnames", {}).values() for b in net["bits"]
                            if isinstance(b, int)), default=1)
        for c in cells.values():
            for bits in c["connections"].values():
                next_bit = max(next_bit, 1 + max((b for b in bits if isinstance(b, int)), default=0))
        gated: dict[int, tuple[object, object]] = {}            # GCK bit -> (CK bit, enable bit)
        for name, c in icgs.items():
            con = c["connections"]
            ck, e, gck = con["CK"][0], con["E"][0], con["GCK"][0]
            if "SE" in con and con["SE"][0] != "0":
                en = next_bit
                next_bit += 1
                cells[f"{name}$icg_or"] = {"hide_name": 1, "type": "$_OR_", "parameters": {},
                                           "attributes": {}, "port_directions":
                                           {"A": "input", "B": "input", "Y": "output"},
                                           "connections": {"A": [e], "B": [con["SE"][0]], "Y": [en]}}
                e = en
            gated[gck] = (ck, e)
            del cells[name]
        # gated clock through clock buffers (CTS), if any survived flattening
        changed = True
        while changed:
            changed = False
            for name, c in list(cells.items()):
                if c["type"] == "$_BUF_" and c["connections"]["A"][0] in gated:
                    gated[c["connections"]["Y"][0]] = gated[c["connections"]["A"][0]]
                    del cells[name]
                    changed = True
        n_ff = 0
        for name, c in list(cells.items()):
            ports = c["connections"]
            clk_port = {"$dff": "CLK", "$adff": "CLK"}.get(c["type"], "C")
            if clk_port not in ports or ports[clk_port][0] not in gated:
                continue
            if c["type"] not in FF_MAP:
                sys.exit(f"icg_fold: {name}: gated flop of unsupported type {c['type']}")
            ck, e = gated[ports[clk_port][0]]
            new_type, cp, ep, params = FF_MAP[c["type"]]
            c["type"] = new_type
            ports[cp] = [ck]
            ports[ep] = [e]
            c.setdefault("port_directions", {})[ep] = "input"
            c["parameters"].update(params)
            n_ff += 1
        # anything else still on a gated clock would be a structure this fold does not model
        for name, c in cells.items():
            for p, bits in c["connections"].items():
                if c.get("port_directions", {}).get(p) == "input" and any(b in gated for b in bits):
                    sys.exit(f"icg_fold: {name}.{p} ({c['type']}) is driven by a gated clock")
        print(f"[icg_fold] {mname}: {len(icgs)} clock gates folded into {n_ff} enable flip-flops")
        total_icg += len(icgs)
        total_ff += n_ff
    name_cell_flops(design)
    json.dump(design, open(dst, "w"))
    if total_icg == 0:
        print("[icg_fold] no clock gates found")


if __name__ == "__main__":
    main()
