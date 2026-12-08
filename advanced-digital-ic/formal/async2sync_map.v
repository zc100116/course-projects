// Turn every asynchronous set/reset flip-flop into the matching synchronous one.
// Used on BOTH sides of the equivalence check (lec_regcorr.sh), so the reset is a
// common ordinary input there. Unlike Yosys' async2sync, the register keeps driving
// its own (named) wire, which the register correspondence needs.
module \$_DFF_PN0_ (input D, C, R, output Q); \$_SDFF_PN0_ _TECHMAP_REPLACE_ (.D(D), .C(C), .R(R), .Q(Q)); endmodule
module \$_DFF_PN1_ (input D, C, R, output Q); \$_SDFF_PN1_ _TECHMAP_REPLACE_ (.D(D), .C(C), .R(R), .Q(Q)); endmodule
module \$_DFF_PP0_ (input D, C, R, output Q); \$_SDFF_PP0_ _TECHMAP_REPLACE_ (.D(D), .C(C), .R(R), .Q(Q)); endmodule
module \$_DFF_PP1_ (input D, C, R, output Q); \$_SDFF_PP1_ _TECHMAP_REPLACE_ (.D(D), .C(C), .R(R), .Q(Q)); endmodule
