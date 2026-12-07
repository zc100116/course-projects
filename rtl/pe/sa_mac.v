// -----------------------------------------------------------------------------
// sa_mac: fused multiply-accumulate, the combinational datapath of the PE.
//
//     sum = acc + a * b   (mod 2^32)
//
// a, b are 9-bit two's-complement operands (INT8 values already sign- or zero-
// extended at the array edge). Structure:
//     sa_booth9    radix-4 Booth encoding + 5 partial-product rows
//     sa_tree_mac  one Dadda tree that reduces the PP rows, the neg bits, the
//                  sign-extension constant AND the accumulator row to 2 rows
//                  (max column height 7, 4 full-adder stages)
//     sa_cpa32     the single 32-bit carry-propagate adder (ARCH selects the
//                  prefix structure)
// Folding the accumulator into the tree removes the second carry-propagate adder
// that a multiply-then-add MAC would need.
// -----------------------------------------------------------------------------
module sa_mac #(
    parameter integer CPA_ARCH = 2   // 0 ripple, 1 Sklansky, 2 Kogge-Stone, 3 Brent-Kung, 4 Han-Carlson
) (
    input  wire [8:0]  a,
    input  wire [8:0]  b,
    input  wire [31:0] acc,
    output wire [31:0] sum
);
    wire [9:0]  pp0, pp1, pp2, pp3, pp4;
    wire [4:0]  neg;
    wire [31:0] row_s, row_c;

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

    sa_tree_mac u_tree (
        .pp0   (pp0),
        .pp1   (pp1),
        .pp2   (pp2),
        .pp3   (pp3),
        .pp4   (pp4),
        .neg   (neg),
        .acc   (acc),
        .row_s (row_s),
        .row_c (row_c)
    );

    sa_cpa32 #(
        .ARCH (CPA_ARCH)
    ) u_cpa (
        .x (row_s),
        .y (row_c),
        .s (sum)
    );
endmodule
