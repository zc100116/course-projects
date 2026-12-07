// -----------------------------------------------------------------------------
// Experiment-only datapath variants (not part of the final design).
//   exp_mul     : stand-alone 9x9 multiplier, p = a*b
//                 (Booth + 3-stage Dadda tree + 18-bit CPA)
//   exp_mac_sep : multiply-then-add MAC, two CPAs in series
//                 (exp_mul, then 32-bit sa_cpa32 adds the sign-extended product)
//   exp_mac_csa : carry-save MAC (variant V3), accumulator kept as two vectors,
//                 no CPA inside the loop (Booth + 4-stage Dadda tree only)
// -----------------------------------------------------------------------------
module exp_mul #(
    parameter integer CPA_ARCH = 2
) (
    input  wire [8:0]  a,
    input  wire [8:0]  b,
    output wire [17:0] p
);
    wire [9:0]  pp0, pp1, pp2, pp3, pp4;
    wire [4:0]  neg;
    wire [17:0] row_s, row_c;

    sa_booth9 u_booth (
        .x   (a),
        .y   (b),
        .pp0 (pp0),
        .pp1 (pp1),
        .pp2 (pp2),
        .pp3 (pp3),
        .pp4 (pp4),
        .neg (neg)
    );

    exp_tree_mul u_tree (
        .pp0   (pp0),
        .pp1   (pp1),
        .pp2   (pp2),
        .pp3   (pp3),
        .pp4   (pp4),
        .neg   (neg),
        .row_s (row_s),
        .row_c (row_c)
    );

    exp_cpa18 #(
        .ARCH (CPA_ARCH)
    ) u_cpa (
        .x (row_s),
        .y (row_c),
        .s (p)
    );
endmodule

module exp_mac_sep #(
    parameter integer CPA_ARCH = 2
) (
    input  wire [8:0]  a,
    input  wire [8:0]  b,
    input  wire [31:0] acc,
    output wire [31:0] sum
);
    wire [17:0] p;

    exp_mul #(
        .CPA_ARCH (CPA_ARCH)
    ) u_mul (
        .a (a),
        .b (b),
        .p (p)
    );

    sa_cpa32 #(
        .ARCH (CPA_ARCH)
    ) u_add (
        .x (acc),
        .y ({{14{p[17]}}, p}),
        .s (sum)
    );
endmodule

module exp_mac_csa (
    input  wire [8:0]  a,
    input  wire [8:0]  b,
    input  wire [31:0] acc_s,
    input  wire [31:0] acc_c,
    output wire [31:0] nxt_s,
    output wire [31:0] nxt_c
);
    wire [9:0] pp0, pp1, pp2, pp3, pp4;
    wire [4:0] neg;

    sa_booth9 u_booth (
        .x   (a),
        .y   (b),
        .pp0 (pp0),
        .pp1 (pp1),
        .pp2 (pp2),
        .pp3 (pp3),
        .pp4 (pp4),
        .neg (neg)
    );

    exp_tree_csa u_tree (
        .pp0   (pp0),
        .pp1   (pp1),
        .pp2   (pp2),
        .pp3   (pp3),
        .pp4   (pp4),
        .neg   (neg),
        .acc_s (acc_s),
        .acc_c (acc_c),
        .row_s (nxt_s),
        .row_c (nxt_c)
    );
endmodule
