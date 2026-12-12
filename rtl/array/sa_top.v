// -----------------------------------------------------------------------------
// sa_top: INT8 systolic-array GEMM core (spec v1.0).
//
//   C_tile (N x N, INT32) = A_tile (N x K) * B_tile (K x N), INT8 operands,
//   signed or unsigned per beat, K arbitrary (no overflow for K <= 33025).
//
//   Input : one beat per cycle = column k of A + row k of B (valid/ready),
//           in_last marks k = K-1.
//   Output: per column j, the N results of a tile leave in row order 0..N-1,
//           one every 2 cycles: C[i][j] is on out_data[j] right after clock
//           edge t_L + 2 + 2i + j, where t_L is the edge that accepted the
//           tile's last beat (spec sec. 3.3). No back-pressure on the outputs.
//   Overlap: the next tile computes while the previous one drains; in_ready
//           refuses a last beat that would end an even number d <= 2N-2 of
//           cycles after an earlier tile's last beat (odd distances are free).
// -----------------------------------------------------------------------------
module sa_top #(
    parameter integer N        = 8,
    parameter integer CPA_ARCH = 1    // final adder of the PE MAC (see sa_cpa32)
) (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            in_valid,
    output wire            in_ready,
    input  wire            in_last,
    input  wire            in_a_signed,
    input  wire            in_b_signed,
    input  wire [N*8-1:0]  in_a,
    input  wire [N*8-1:0]  in_b,
    output wire [N-1:0]    out_valid,
    output wire [N*32-1:0] out_data
);
    wire [N*9-1:0] a_edge, b_edge;
    wire [N-1:0]   v_edge, l_edge;

    sa_in #(
        .N (N)
    ) u_in (
        .clk         (clk),
        .rst_n       (rst_n),
        .in_valid    (in_valid),
        .in_ready    (in_ready),
        .in_last     (in_last),
        .in_a_signed (in_a_signed),
        .in_b_signed (in_b_signed),
        .in_a        (in_a),
        .in_b        (in_b),
        .a_edge      (a_edge),
        .v_edge      (v_edge),
        .l_edge      (l_edge),
        .b_edge      (b_edge)
    );

    sa_array #(
        .N        (N),
        .CPA_ARCH (CPA_ARCH)
    ) u_array (
        .clk       (clk),
        .rst_n     (rst_n),
        .a_edge    (a_edge),
        .v_edge    (v_edge),
        .l_edge    (l_edge),
        .b_edge    (b_edge),
        .out_valid (out_valid),
        .out_data  (out_data)
    );
endmodule
