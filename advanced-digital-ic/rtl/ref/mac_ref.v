// -----------------------------------------------------------------------------
// mac_ref : behavioral reference MAC (baseline "A" in the design-space study)
//
//   acc <= (clr ? 0 : acc) + A*B        (A, B are INT8, signed or unsigned)
//
// Purpose
//   1. Golden RTL for equivalence / simulation checks of the hand-built PE.
//   2. Synthesis baseline: the product is written with '*' and left to the
//      synthesis tool on purpose. The hand-designed Booth/Dadda PE is compared
//      against it.
//   3. Stage-0 smoke test of the sim / P&R / evidence-collection infrastructure.
//
// Signed/unsigned handling: each operand is extended to 9 bits according to its
// mode bit, then a 9x9 signed multiply is done (product fits in 17 bits:
// range [-32640, 65025]).
// Latency: inputs are registered (1 cycle), accumulator updates the next cycle.
// -----------------------------------------------------------------------------
module mac_ref #(
    parameter integer ACC_W = 32
) (
    input  wire             clk,
    input  wire             rst_n,     // async active-low reset
    input  wire             en,        // accumulate this cycle's operands
    input  wire             clr,       // with en: start a new sum (acc <= A*B)
    input  wire             a_signed,  // 1: a is two's complement INT8
    input  wire             b_signed,  // 1: b is two's complement INT8
    input  wire [7:0]       a,
    input  wire [7:0]       b,
    output reg  [ACC_W-1:0] acc
);
    reg signed [8:0] ra, rb;
    reg              ren, rclr;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ra <= 9'sd0; rb <= 9'sd0; ren <= 1'b0; rclr <= 1'b0;
        end else begin
            ra   <= {a_signed & a[7], a};
            rb   <= {b_signed & b[7], b};
            ren  <= en;
            rclr <= clr;
        end
    end

    wire signed [17:0]      prod     = ra * rb;
    wire        [ACC_W-1:0] prod_ext = {{(ACC_W-18){prod[17]}}, prod};

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)   acc <= {ACC_W{1'b0}};
        else if (ren) acc <= (rclr ? {ACC_W{1'b0}} : acc) + prod_ext;
    end
endmodule
