// -----------------------------------------------------------------------------
// sa_booth9: radix-4 (modified) Booth front end of a 9x9 two's-complement multiply.
//
// Multiplier y is extended to 10 bits (y9 = y8) with y_-1 = 0 and cut into 5 groups
// {y[2g+1], y[2g], y[2g-1]}, g = 0..4. Each group selects a digit:
//     group : 000 001 010 011 100 101 110 111
//     digit :  0  +1  +1  +2  -2  -1  -1   0
// encoded as neg (sign), one (|d| = 1), two (|d| = 2).
//
// Partial product g (weight 4^g), 10 bits:
//     m  = |d| * x                 (x sign-extended to 10 bits, or 2x)
//     p  = m ^ {10{neg}}           ones' complement for negative digits;
//                                  the missing +1 is output separately as neg[g]
//     pp = {~p[9], p[8:0]}         sign bit inverted: -s*2^9 = ~s*2^9 - 2^9. The -2^9
//                                  terms of all rows are one constant, added once in the
//                                  Dadda tree, so no row needs sign extension.
// (Group 111: neg = 1, m = 0 -> p = all ones = -1, plus neg = +1 -> 0. Correct.)
// -----------------------------------------------------------------------------
module sa_booth9 (
    input  wire [8:0] x,      // multiplicand (9-bit two's complement)
    input  wire [8:0] y,      // multiplier   (9-bit two's complement)
    output wire [9:0] pp0,    // partial product rows, weight 4^g
    output wire [9:0] pp1,
    output wire [9:0] pp2,
    output wire [9:0] pp3,
    output wire [9:0] pp4,
    output wire [4:0] neg     // +1 correction of each row, at column 2g
);
    wire [10:0] ye = {y[8], y, 1'b0};   // ye[k+1] = y_k, ye[0] = y_-1 = 0, ye[10] = y_9 = y_8
    wire [9:0]  x1 = {x[8], x};         // 1 * x, sign-extended to 10 bits
    wire [9:0]  x2 = {x, 1'b0};         // 2 * x
    wire [9:0]  pp [0:4];

    genvar g;
    generate
        for (g = 0; g < 5; g = g + 1) begin : grp
            wire [2:0] y3  = ye[2*g+2 : 2*g];                    // {y[2g+1], y[2g], y[2g-1]}
            wire       one = y3[1] ^ y3[0];
            wire       two = (y3[2] ^ y3[1]) & ~(y3[1] ^ y3[0]);
            wire [9:0] m   = ({10{one}} & x1) | ({10{two}} & x2);
            wire [9:0] p   = m ^ {10{y3[2]}};
            assign neg[g] = y3[2];
            assign pp[g]  = {~p[9], p[8:0]};
        end
    endgenerate

    assign pp0 = pp[0];
    assign pp1 = pp[1];
    assign pp2 = pp[2];
    assign pp3 = pp[3];
    assign pp4 = pp[4];
endmodule
