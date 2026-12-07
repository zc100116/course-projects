// -----------------------------------------------------------------------------
// sa_cells: basic arithmetic cells of the partial-product reduction trees.
//   sa_fa : full adder (3:2 counter)  s = a ^ b ^ ci,  co = maj(a, b, ci)
//   sa_ha : half adder (2:2 counter)  s = a ^ b,       co = a & b
// The generated Dadda trees (rtl/pe/gen/sa_tree_mac.v) are built only from these.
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
