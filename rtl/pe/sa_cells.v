// -----------------------------------------------------------------------------
// sa_cells: basic arithmetic cells of the partial-product reduction trees.
//   sa_fa : full adder (3:2 counter)  s = a ^ b ^ ci,  co = maj(a, b, ci)
//   sa_ha : half adder (2:2 counter)  s = a ^ b,       co = a & b
//   sa_icg: integrated clock gate, gclk = clk & (en latched while clk is low)
// The generated Dadda trees (rtl/pe/gen/sa_tree_mac.v) are built only from sa_fa/sa_ha.
// -----------------------------------------------------------------------------
module sa_fa (
    input  wire a,
    input  wire b,
    input  wire ci,
    output wire s,
    output wire co
);
    assign s  = a ^ b ^ ci;
    assign co = (a & b) | (a & ci) | (b & ci);
endmodule

module sa_ha (
    input  wire a,
    input  wire b,
    output wire s,
    output wire co
);
    assign s  = a ^ b;
    assign co = a & b;
endmodule

// Integrated clock gate. Synthesis instantiates the nangate45 latch-based ICG
// CLKGATE_X1 (clock_gating_integrated_cell : latch_posedge); simulation uses the
// same behaviour: en is sampled by a latch that is transparent while clk is low,
// so gclk never glitches and en may change anywhere in the clk-high phase.
module sa_icg (
    input  wire clk,
    input  wire en,
    output wire gclk
);
`ifdef SYNTHESIS
    CLKGATE_X1 u_cg (
        .CK  (clk),
        .E   (en),
        .GCK (gclk)
    );
`else
    reg en_l;

    always @(clk or en)
        if (!clk)
            en_l = en;

    assign gclk = clk & en_l;
`endif
endmodule
