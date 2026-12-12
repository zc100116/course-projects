# PE design-space experiments (nangate45, full ORFS flow, post-route)

area = post-route standard-cell area (um^2); Tmin = clock period - WNS (ns); power = ORFS report_power at the target clock (default activity).

## E1

| variant | description | area @1.5ns | power @1.5ns (mW) | WNS @1.5ns | area @0.9ns | Tmin @0.9ns | fmax (MHz) |
|---|---|---|---|---|---|---|---|
| mul_A | '*' default mapping | 790 | 0.582 | +0.435 | 878 | 0.970 | 1031 |
| mul_B | '*' + tool operator selection | 844 | 0.583 | +0.379 | 1028 | 1.021 | 980 |
| mul_C | hand Booth + Dadda + KS | 721 | 0.593 | +0.416 | 867 | 0.919 | 1088 |

## E2

| variant | description | area @1.5ns | power @1.5ns (mW) | WNS @1.5ns | area @0.9ns | Tmin @0.9ns | fmax (MHz) |
|---|---|---|---|---|---|---|---|
| mac_A | '*' and '+' default mapping | 1485 | 1.277 | +0.007 | 1671 | 1.480 | 676 |
| mac_B | '*','+' + tool operator selection | 1579 | 1.312 | +0.006 | 1941 | 1.456 | 687 |
| mac_sep | hand, multiply then add (2 CPAs) | 1259 | 1.113 | +0.044 | 1604 | 1.370 | 730 |
| mac_fused | hand, fused MAC (1 CPA)  [baseline] | 1312 | 1.141 | +0.304 | 1652 | 1.041 | 961 |
| mac_csa | hand, carry-save acc (no CPA in loop) | 1864 | 1.872 | +0.588 | 1874 | 0.813 | 1230 |

## E3

| variant | description | area @1.5ns | power @1.5ns (mW) | WNS @1.5ns | area @0.9ns | Tmin @0.9ns | fmax (MHz) |
|---|---|---|---|---|---|---|---|
| cpa_rc | fused MAC, ripple-carry | 1119 | 0.888 | -0.784 | 1135 | 2.284 | 438 |
| cpa_sk | fused MAC, Sklansky | 1190 | 1.020 | +0.268 | 1441 | 1.075 | 930 |
| cpa_bk | fused MAC, Brent-Kung | 1188 | 0.993 | +0.195 | 1396 | 1.143 | 875 |
| cpa_hc | fused MAC, Han-Carlson | 1209 | 1.021 | +0.166 | 1524 | 1.071 | 934 |
