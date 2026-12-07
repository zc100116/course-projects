// -----------------------------------------------------------------------------
// sa_in: array input stage (spec sec. 5.1, 5.2)
//
//   * tile controller: in_ready is pulled low only when the beat on the input is
//     the LAST beat of a tile and fewer than P_MIN = 2N-1 cycles have passed since
//     the previous tile's last beat was accepted. This keeps consecutive results
//     on the upward result chain from colliding (spec sec. 5.4).
//   * operand extension: INT8 -> 9-bit two's complement per the mode bits.
//   * skew: row i of A (with its v / l control bits) is delayed by i cycles,
//     column j of B by j cycles, so that A[i][k] and B[k][j] meet in PE(i,j).
//
// Timing: a beat accepted at clock edge t is in the input register after t;
// row i reaches PE(i,0) (its a_q register) at edge t + 1 + i, column j reaches
// PE(0,j) at edge t + 1 + j.
// -----------------------------------------------------------------------------
module sa_in #(
    parameter integer N = 8
) (
    input  wire           clk,
    input  wire           rst_n,
    // input stream
    input  wire           in_valid,
    output wire           in_ready,
    input  wire           in_last,
    input  wire           in_a_signed,
    input  wire           in_b_signed,
    input  wire [N*8-1:0] in_a,       // A[:,k], element i at [8i +: 8]
    input  wire [N*8-1:0] in_b,       // B[k,:], element j at [8j +: 8]
    // to the array edges
    output wire [N*9-1:0] a_edge,     // row i operand into PE(i,0)
    output wire [N-1:0]   v_edge,     // row i beat valid
    output wire [N-1:0]   l_edge,     // row i last beat
    output wire [N*9-1:0] b_edge      // column j operand into PE(0,j)
);
    localparam integer          P_MIN = 2 * N - 1;
    localparam integer          GW    = $clog2(P_MIN + 1);
    localparam [GW-1:0]         P_MIN_V = P_MIN;
    localparam [GW-1:0]         ONE_V   = 1;

    // ---------------------------------------------------------------- tile controller
    reg  [GW-1:0] gap;                 // cycles since the last "last beat", saturating at P_MIN
    wire          too_soon = (gap < P_MIN_V);
    assign in_ready = ~(in_valid & in_last & too_soon);
    wire          accept   = in_valid & in_ready;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)                 gap <= P_MIN_V;
        else if (accept & in_last)  gap <= ONE_V;
        else if (too_soon)          gap <= gap + 1'b1;
    end

    // ---------------------------------------------------------------- input register
    reg [N*9-1:0] a0, b0;
    reg           v0, l0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            v0 <= 1'b0;
            l0 <= 1'b0;
        end else begin
            v0 <= accept;
            l0 <= accept & in_last;
        end
    end

    integer e;
    always @(posedge clk) begin
        for (e = 0; e < N; e = e + 1) begin
            a0[9*e +: 9] <= {in_a_signed & in_a[8*e+7], in_a[8*e +: 8]};
            b0[9*e +: 9] <= {in_b_signed & in_b[8*e+7], in_b[8*e +: 8]};
        end
    end

    // ---------------------------------------------------------------- triangular skew
    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : skew
            if (i == 0) begin : g_direct
                assign a_edge[0 +: 9] = a0[0 +: 9];
                assign v_edge[0]      = v0;
                assign l_edge[0]      = l0;
                assign b_edge[0 +: 9] = b0[0 +: 9];
            end else begin : g_delay
                // row i of A with its control bits, and column i of B: i stages each,
                // kept as shift vectors (newest stage in the low bits)
                reg [9*i-1:0] a_d, b_d;
                reg [i-1:0]   v_d, l_d;

                if (i == 1) begin : g_one
                    always @(posedge clk) begin
                        a_d <= a0[9*i +: 9];
                        b_d <= b0[9*i +: 9];
                    end
                end else begin : g_many
                    always @(posedge clk) begin
                        a_d <= {a_d[9*(i-1)-1:0], a0[9*i +: 9]};
                        b_d <= {b_d[9*(i-1)-1:0], b0[9*i +: 9]};
                    end
                end

                always @(posedge clk or negedge rst_n) begin
                    if (!rst_n) begin
                        v_d <= {i{1'b0}};
                        l_d <= {i{1'b0}};
                    end else begin
                        v_d <= {v_d, v0};
                        l_d <= {l_d, l0};
                    end
                end

                assign a_edge[9*i +: 9] = a_d[9*(i-1) +: 9];
                assign v_edge[i]        = v_d[i-1];
                assign l_edge[i]        = l_d[i-1];
                assign b_edge[9*i +: 9] = b_d[9*(i-1) +: 9];
            end
        end
    endgenerate
endmodule
