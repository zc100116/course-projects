// -----------------------------------------------------------------------------
// Experiment wrappers for the PE-level design-space study (E1-E3).
// Same registered interface for every variant, so that post-route area and the
// register-to-register critical path can be compared one to one.
//
// exp_mac : acc <= (clr ? 0 : acc) + A*B          (A, B INT8 signed/unsigned)
//   inputs are registered (9-bit extension done before the register),
//   the accumulator update is one register-to-register path.
//   ARCH = 0 : behavioral '*' and '+' (synthesis tool decides the structure)
//          1 : fused MAC sa_mac (Booth + Dadda incl. acc + one CPA)  <- baseline
//          2 : multiply-then-add exp_mac_sep (two CPAs in series)
//          3 : carry-save MAC exp_mac_csa; acc kept as two vectors, resolved by a
//              registered CPA outside the loop (acc_out has one extra cycle latency)
//   CPA_ARCH : prefix adder structure, see sa_cpa32
//
// exp_mulr : p <= A*B (registered in and out), multiplier only
//   ARCH = 0 : behavioral '*'     1 : exp_mul (Booth + Dadda + 18-bit CPA)
// -----------------------------------------------------------------------------
module exp_mac #(
    parameter integer ARCH     = 1,
    parameter integer CPA_ARCH = 2
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        en,
    input  wire        clr,
    input  wire        a_signed,
    input  wire        b_signed,
    input  wire [7:0]  a,
    input  wire [7:0]  b,
    output wire [31:0] acc_out
);
    reg [8:0] ra, rb;
    reg       ren, rclr;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ren  <= 1'b0;
            rclr <= 1'b0;
        end else begin
            ren  <= en;
            rclr <= clr;
        end
    end

    always @(posedge clk) begin
        ra <= {a_signed & a[7], a};
        rb <= {b_signed & b[7], b};
    end

    generate
        if (ARCH == 3) begin : g_csa
            reg  [31:0] acc_s, acc_c, acc_q;
            wire [31:0] nxt_s, nxt_c, resolved;

            exp_mac_csa u_mac (
                .a     (ra),
                .b     (rb),
                .acc_s (rclr ? 32'd0 : acc_s),
                .acc_c (rclr ? 32'd0 : acc_c),
                .nxt_s (nxt_s),
                .nxt_c (nxt_c)
            );

            sa_cpa32 #(
                .ARCH (CPA_ARCH)
            ) u_cpa (
                .x (acc_s),
                .y (acc_c),
                .s (resolved)
            );

            always @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    acc_s <= 32'd0;
                    acc_c <= 32'd0;
                end else if (ren) begin
                    acc_s <= nxt_s;
                    acc_c <= nxt_c;
                end
            end

            always @(posedge clk) acc_q <= resolved;
            assign acc_out = acc_q;
        end else begin : g_cpa
            reg  [31:0] acc;
            wire [31:0] acc_in = rclr ? 32'd0 : acc;
            wire [31:0] sum;

            if (ARCH == 0) begin : g_ref
                wire signed [17:0] p = $signed(ra) * $signed(rb);
                assign sum = acc_in + {{14{p[17]}}, p};
            end else if (ARCH == 1) begin : g_fused
                sa_mac #(
                    .CPA_ARCH (CPA_ARCH)
                ) u_mac (
                    .a   (ra),
                    .b   (rb),
                    .acc (acc_in),
                    .sum (sum)
                );
            end else begin : g_sep
                exp_mac_sep #(
                    .CPA_ARCH (CPA_ARCH)
                ) u_mac (
                    .a   (ra),
                    .b   (rb),
                    .acc (acc_in),
                    .sum (sum)
                );
            end

            always @(posedge clk or negedge rst_n) begin
                if (!rst_n)   acc <= 32'd0;
                else if (ren) acc <= sum;
            end
            assign acc_out = acc;
        end
    endgenerate
endmodule

module exp_mulr #(
    parameter integer ARCH     = 1,
    parameter integer CPA_ARCH = 2
) (
    input  wire        clk,
    input  wire        a_signed,
    input  wire        b_signed,
    input  wire [7:0]  a,
    input  wire [7:0]  b,
    output reg  [17:0] p_out
);
    reg  [8:0]  ra, rb;
    wire [17:0] p;

    generate
        if (ARCH == 0) begin : g_ref
            assign p = $signed(ra) * $signed(rb);
        end else begin : g_hand
            exp_mul #(
                .CPA_ARCH (CPA_ARCH)
            ) u_mul (
                .a (ra),
                .b (rb),
                .p (p)
            );
        end
    endgenerate

    always @(posedge clk) begin
        ra    <= {a_signed & a[7], a};
        rb    <= {b_signed & b[7], b};
        p_out <= p;
    end
endmodule
