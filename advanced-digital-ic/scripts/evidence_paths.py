"""Directory names shared by the ORFS collector and experiment reader."""
import sys

EXPERIMENTS = {
    "mul_A": "E1_乘法器_默认综合",
    "mul_B": "E1_乘法器_工具选择算子",
    "mul_C": "E1_乘法器_Booth_Dadda_Kogge-Stone",
    "mac_A": "E2_乘累加_默认综合",
    "mac_B": "E2_乘累加_工具选择算子",
    "mac_sep": "E2_乘累加_先乘后加",
    "mac_fused": "E2_乘累加_融合MAC_Kogge-Stone",
    "mac_csa": "E2_乘累加_进位保留",
    "cpa_rc": "E3_加法器_行波进位",
    "cpa_sk": "E3_加法器_Sklansky",
    "cpa_bk": "E3_加法器_Brent-Kung",
    "cpa_hc": "E3_加法器_Han-Carlson",
}


def implementation_dir(platform, design, variant):
    if platform == "nangate45":
        if design == "exp":
            name, _, clock = variant.rpartition("_")
            if name in EXPERIMENTS and clock in ("t0p9", "t1p5"):
                return EXPERIMENTS[name] + "_" + clock[1:].replace("p", ".") + "ns"
        if design == "mac_ref" and variant == "base":
            return "参考MAC_综合与布局布线"
        if design == "sa_top":
            for n in (8, 16):
                for suffix, version in (("", "V1"), ("_v2", "V2")):
                    if variant == f"n{n}_t1p2{suffix}":
                        return f"{n}x{n}_综合与布局布线_{version}_1.2ns"
    return f"综合与布局布线_{platform}_{design}_{variant}"


if __name__ == "__main__":
    print(implementation_dir(*sys.argv[1:]))
