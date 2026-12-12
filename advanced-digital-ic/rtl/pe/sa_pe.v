// -----------------------------------------------------------------------------
// sa_pe: processing element of the output-stationary systolic array (spec sec. 5.3).
//
// Data movement
//   a (9 b), v, l : left -> right   (v = beat valid, l = last beat of the tile)
//   b (9 b)       : top  -> bottom
//   sh, sh_v      : bottom -> top   (result chain, one row per cycle)
//
// Every cycle
//   sum = acc + a_q * b_q                         (sa_mac, fused)
//   if (v_q)          acc <= l_q ? 0 : sum        (clear after the last beat)
//   if (v_q && l_q)   {sh, sh_v} <= {sum, 1}      (load this tile's result)
//   else              {sh, sh_v} <= {sh_in, sh_v_in}  (shift the chain up)
//
// Clock gating (two sa_icg per PE): acc is clocked only when v_q = 1 (a beat is
// present); sh only when it is loaded or a valid result arrives from below
// (load | sh_v_in), so an idle chain register gets no clock at all.
//
// Reset: only the control bits (v_q, l_q, sh_v) and acc are reset; data registers
// are don't-care until their valid bit says otherwise.
// -----------------------------------------------------------------------------
module sa_pe #(
    parameter integer CPA_ARCH = 1
) (
    input  wire        clk,
    input  wire        rst_n,
    // from the left neighbour
    input  wire [8:0]  a_in,
    input  wire        v_in,
    input  wire        l_in,
    // from the upper neighbour
    input  wire [8:0]  b_in,
    // result chain from the PE below
    input  wire [31:0] sh_in,
    input  wire        sh_v_in,
    // to the right neighbour
    output wire [8:0]  a_out,
    output wire        v_out,
    output wire        l_out,
    // to the lower neighbour
    output wire [8:0]  b_out,
    // result chain to the PE above
    output wire [31:0] sh_out,
    output wire        sh_v_out
);
    reg  [8:0]  a_q, b_q;
    reg         v_q, l_q;
    reg  [31:0] acc;
    reg  [31:0] sh;
    reg         sh_v;
    wire [31:0] sum;
    wire        load  = v_q & l_q;
    wire        sh_en = load | sh_v_in;
    wire        clk_acc, clk_sh;

    sa_mac #(
        .CPA_ARCH (CPA_ARCH)
    ) u_mac (
        .a   (a_q),
        .b   (b_q),
        .acc (acc),
        .sum (sum)
    );

    // operand pipeline (no reset: qualified by v_q)
    always @(posedge clk) begin
        a_q <= a_in;
        b_q <= b_in;
    end

    // clock gates
    sa_icg u_icg_acc (
        .clk  (clk),
        .en   (v_q),
        .gclk (clk_acc)
    );

    sa_icg u_icg_sh (
        .clk  (clk),
        .en   (sh_en),
        .gclk (clk_sh)
    );

    // control bits
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            v_q <= 1'b0;
            l_q <= 1'b0;
        end else begin
            v_q <= v_in;
            l_q <= l_in;
        end
    end

    // accumulator: clocked only while a beat is present (v_q)
    always @(posedge clk_acc or negedge rst_n) begin
        if (!rst_n) acc <= 32'd0;
        else        acc <= l_q ? 32'd0 : sum;
    end

    // result chain: clocked only on load or when a valid result arrives from below
    always @(posedge clk_sh) begin
        sh <= load ? sum : sh_in;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) sh_v <= 1'b0;
        else        sh_v <= load | sh_v_in;
    end

    assign a_out    = a_q;
    assign v_out    = v_q;
    assign l_out    = l_q;
    assign b_out    = b_q;
    assign sh_out   = sh;
    assign sh_v_out = sh_v;
endmodule
