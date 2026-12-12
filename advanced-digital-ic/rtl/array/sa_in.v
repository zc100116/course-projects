// -----------------------------------------------------------------------------
// sa_in: array input stage (spec sec. 5.1, 5.2)
//
//   * tile controller (parity-aware): two tiles whose last beats are accepted d
//     cycles apart collide on the upward result chain iff d is even and
//     d <= 2N-2 (spec sec. 5.4). in_ready is pulled low only when the beat on the
//     input is the LAST beat of a tile and it would end at such a distance from an
//     earlier tile; odd distances are always allowed.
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
    localparam integer HW = 2 * N - 2;     // collision window (cycles)

    // ---------------------------------------------------------------- tile controller
    // hist[d-1] = 1: a tile's last beat was accepted d cycles ago (d = 1 .. 2N-2)
    reg  [HW-1:0] hist;
    wire [HW-1:0] even_hit;

    genvar d;
    generate
        for (d = 0; d < HW; d = d + 1) begin : g_par
            if (d % 2 == 1) begin : g_even          // bit d holds distance d+1 (even)
                assign even_hit[d] = hist[d];
            end else begin : g_odd
                assign even_hit[d] = 1'b0;
            end
        end
    endgenerate

    wire conflict = |even_hit;
    assign in_ready = ~(in_valid & in_last & conflict);
    wire accept     = in_valid & in_ready;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) hist <= {HW{1'b0}};
        else        hist <= {hist[HW-2:0], accept & in_last};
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
