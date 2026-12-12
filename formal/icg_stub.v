// Black-box declarations of the nangate45 clock-gating cells for equivalence checking
// (yosys read_liberty skips their statetable); formal/icg_fold.py removes them.
(* blackbox *) module CLKGATE_X1 (input CK, input E, output GCK); endmodule
(* blackbox *) module CLKGATE_X2 (input CK, input E, output GCK); endmodule
(* blackbox *) module CLKGATE_X4 (input CK, input E, output GCK); endmodule
(* blackbox *) module CLKGATE_X8 (input CK, input E, output GCK); endmodule
(* blackbox *) module CLKGATETST_X1 (input CK, input E, input SE, output GCK); endmodule
(* blackbox *) module CLKGATETST_X2 (input CK, input E, input SE, output GCK); endmodule
(* blackbox *) module CLKGATETST_X4 (input CK, input E, input SE, output GCK); endmodule
(* blackbox *) module CLKGATETST_X8 (input CK, input E, input SE, output GCK); endmodule
