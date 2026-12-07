// -----------------------------------------------------------------------------
// sa_array: N x N output-stationary systolic array of sa_pe.
//   a, v, l flow left -> right, b flows top -> bottom, the result chain (sh, sh_v)
//   flows bottom -> top and leaves the array at the top of each column.
// -----------------------------------------------------------------------------
module sa_array #(
    parameter integer N        = 8,
    parameter integer CPA_ARCH = 1
) (
    input  wire            clk,
    input  wire            rst_n,
    input  wire [N*9-1:0]  a_edge,     // row i operand into PE(i,0)
    input  wire [N-1:0]    v_edge,
    input  wire [N-1:0]    l_edge,
    input  wire [N*9-1:0]  b_edge,     // column j operand into PE(0,j)
    output wire [N-1:0]    out_valid,  // column j result valid (top of the chain)
    output wire [N*32-1:0] out_data    // column j result at [32j +: 32]
);
    // inter-PE nets, PE(i,j) has index p = i*N + j
    wire [N*N*9-1:0]  a_o, b_o;
    wire [N*N-1:0]    v_o, l_o, shv_o;
    wire [N*N*32-1:0] sh_o;

    genvar i, j;
    generate
        for (i = 0; i < N; i = i + 1) begin : row
            for (j = 0; j < N; j = j + 1) begin : col
                localparam integer P = i * N + j;

                wire [8:0]  a_in, b_in;
                wire        v_in, l_in, q_in;
                wire [31:0] s_in;

                // left neighbour or array edge
                if (j == 0) begin : g_left_edge
                    assign a_in = a_edge[9*i +: 9];
                    assign v_in = v_edge[i];
                    assign l_in = l_edge[i];
                end else begin : g_left_pe
                    assign a_in = a_o[9*(P-1) +: 9];
                    assign v_in = v_o[P-1];
                    assign l_in = l_o[P-1];
                end

                // upper neighbour or array edge
                if (i == 0) begin : g_top_edge
                    assign b_in = b_edge[9*j +: 9];
                end else begin : g_top_pe
                    assign b_in = b_o[9*(P-N) +: 9];
                end

                // result chain from the PE below; the bottom row starts an empty chain
                if (i == N - 1) begin : g_bottom_edge
                    assign s_in = 32'd0;
                    assign q_in = 1'b0;
                end else begin : g_bottom_pe
                    assign s_in = sh_o[32*(P+N) +: 32];
                    assign q_in = shv_o[P+N];
                end

                sa_pe #(
                    .CPA_ARCH (CPA_ARCH)
                ) u_pe (
                    .clk      (clk),
                    .rst_n    (rst_n),
                    .a_in     (a_in),
                    .v_in     (v_in),
                    .l_in     (l_in),
                    .b_in     (b_in),
                    .sh_in    (s_in),
                    .sh_v_in  (q_in),
                    .a_out    (a_o[9*P +: 9]),
                    .v_out    (v_o[P]),
                    .l_out    (l_o[P]),
                    .b_out    (b_o[9*P +: 9]),
                    .sh_out   (sh_o[32*P +: 32]),
                    .sh_v_out (shv_o[P])
                );
            end

        end
        for (j = 0; j < N; j = j + 1) begin : top_edge
            assign out_valid[j]         = shv_o[j];
            assign out_data[32*j +: 32] = sh_o[32*j +: 32];
        end
    endgenerate
endmodule
