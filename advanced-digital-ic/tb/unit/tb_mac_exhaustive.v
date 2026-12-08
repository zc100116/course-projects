// Exhaustive self-checking test of the hand-built arithmetic.
//   All 2^18 pairs of 9-bit two's-complement operands (a superset of the 4 INT8
//   signed/unsigned modes, which only use a9,b9 in [-128,255]); for every pair,
//   16 accumulator values: 0, -1, INT32_MAX, INT32_MIN and 12 random values.
// Devices under test (all must equal the behavioral reference acc + a*b):
//   sa_mac with CPA = ripple / Sklansky / Kogge-Stone / Brent-Kung / Han-Carlson,
//   exp_mul (a*b, 18 bits), exp_mac_sep, exp_mac_csa (acc split randomly into s + c).
`timescale 1ns/1ps
module tb_mac_exhaustive;
    reg  [8:0]  a, b;
    reg  [31:0] acc, split;
    wire [31:0] s_rc, s_sk, s_ks, s_bk, s_hc, s_sep, cs_s, cs_c;
    wire [17:0] p_mul;

    sa_mac #(
        .CPA_ARCH (0)
    ) u_rc (
        .a   (a),
        .b   (b),
        .acc (acc),
        .sum (s_rc)
    );

    sa_mac #(
        .CPA_ARCH (1)
    ) u_sk (
        .a   (a),
        .b   (b),
        .acc (acc),
        .sum (s_sk)
    );

    sa_mac #(
        .CPA_ARCH (2)
    ) u_ks (
        .a   (a),
        .b   (b),
        .acc (acc),
        .sum (s_ks)
    );

    sa_mac #(
        .CPA_ARCH (3)
    ) u_bk (
        .a   (a),
        .b   (b),
        .acc (acc),
        .sum (s_bk)
    );

    sa_mac #(
        .CPA_ARCH (4)
    ) u_hc (
        .a   (a),
        .b   (b),
        .acc (acc),
        .sum (s_hc)
    );

    exp_mul #(
        .CPA_ARCH (2)
    ) u_mul (
        .a (a),
        .b (b),
        .p (p_mul)
    );

    exp_mac_sep #(
        .CPA_ARCH (2)
    ) u_sep (
        .a   (a),
        .b   (b),
        .acc (acc),
        .sum (s_sep)
    );

    exp_mac_csa u_csa (
        .a     (a),
        .b     (b),
        .acc_s (split),
        .acc_c (acc - split),
        .nxt_s (cs_s),
        .nxt_c (cs_c)
    );

    wire signed [17:0] prod = $signed(a) * $signed(b);
    wire        [31:0] ref_sum = acc + {{14{prod[17]}}, prod};

    integer ia, ib, k, n, e_rc, e_sk, e_ks, e_bk, e_hc, e_mul, e_sep, e_csa;
    reg [31:0] accs [0:4];
    initial begin
        n = 0; e_rc = 0; e_sk = 0; e_ks = 0; e_bk = 0; e_hc = 0; e_mul = 0; e_sep = 0; e_csa = 0;
        accs[0] = 32'h0000_0000; accs[1] = 32'hFFFF_FFFF; accs[2] = 32'h7FFF_FFFF; accs[3] = 32'h8000_0000;
        $display("tb_mac_exhaustive: 2^18 operand pairs x 16 accumulator values");
        for (ia = 0; ia < 512; ia = ia + 1) begin
            for (ib = 0; ib < 512; ib = ib + 1) begin
                for (k = 0; k < 16; k = k + 1) begin
                    a = ia[8:0]; b = ib[8:0];
                    acc = (k < 4) ? accs[k] : $urandom;
                    split = $urandom;
                    #1;
                    n = n + 1;
                    if (s_rc  !== ref_sum) e_rc  = e_rc  + 1;
                    if (s_sk  !== ref_sum) e_sk  = e_sk  + 1;
                    if (s_ks  !== ref_sum) e_ks  = e_ks  + 1;
                    if (s_bk  !== ref_sum) e_bk  = e_bk  + 1;
                    if (s_hc  !== ref_sum) e_hc  = e_hc  + 1;
                    if (p_mul !== prod)    e_mul = e_mul + 1;
                    if (s_sep !== ref_sum) e_sep = e_sep + 1;
                    if (cs_s + cs_c !== ref_sum) e_csa = e_csa + 1;
                    if ((e_rc | e_sk | e_ks | e_bk | e_hc | e_mul | e_sep | e_csa) != 0 && n < 20)
                        $display("MISMATCH a=%0d b=%0d acc=%h ref=%h ks=%h", $signed(a), $signed(b), acc, ref_sum, s_ks);
                end
            end
        end
        $display("vectors checked             : %0d", n);
        $display("sa_mac  ripple       errors : %0d", e_rc);
        $display("sa_mac  Sklansky     errors : %0d", e_sk);
        $display("sa_mac  Kogge-Stone  errors : %0d", e_ks);
        $display("sa_mac  Brent-Kung   errors : %0d", e_bk);
        $display("sa_mac  Han-Carlson  errors : %0d", e_hc);
        $display("exp_mul (a*b)        errors : %0d", e_mul);
        $display("exp_mac_sep          errors : %0d", e_sep);
        $display("exp_mac_csa (s+c)    errors : %0d", e_csa);
        if ((e_rc | e_sk | e_ks | e_bk | e_hc | e_mul | e_sep | e_csa) == 0) $display("RESULT: PASS");
        else $display("RESULT: FAIL");
        $finish;
    end
endmodule
