// ============================================================================
// simd_adder_8bit.v : SIMD-reconfigurable 8-bit adder built from two cla_4bit
//   simd_mode = 0 : one 8-bit addition      {cout, sum} = a + b + cin
//   simd_mode = 1 : two independent 4-bit additions
//                   {cout_lo, sum[3:0]} = a[3:0] + b[3:0] + cin
//                   {cout   , sum[7:4]} = a[7:4] + b[7:4] + 0
//   Carry gating cell : cin1 = cout0 & ~simd_mode  (NOR2(~cout0, simd_mode) in silicon)
// ============================================================================
`timescale 1ns/1ps
module simd_adder_core #(
    parameter integer SLICE  = 4,          // bits per CLA slice
    parameter integer NSLICE = 2           // number of slices
) (
    input  wire [SLICE*NSLICE-1:0] a,
    input  wire [SLICE*NSLICE-1:0] b,
    input  wire                    cin,
    input  wire                    simd_mode,
    output wire [SLICE*NSLICE-1:0] sum,
    output wire [NSLICE-1:0]       cout_lane   // carry out of every slice
);
    wire [NSLICE:0] c;
    assign c[0] = cin;
    genvar k;
    generate
        for (k = 0; k < NSLICE; k = k + 1) begin : g_slice
            wire co, unused_p, unused_g;
            cla_4bit u_cla (
                .a   (a[k*SLICE +: SLICE]),
                .b   (b[k*SLICE +: SLICE]),
                .cin (c[k]),
                .sum (sum[k*SLICE +: SLICE]),
                .cout(co), .pg(unused_p), .gg(unused_g));
            assign cout_lane[k] = co;
            // carry-gating cell between slices
            assign c[k+1] = co & ~simd_mode;
        end
    endgenerate
endmodule

// Top level with synchronous input and output registers (Fig. 1(i) of the spec)
module simd_adder_8bit (
    input  wire       clk,
    input  wire       rst_n,      // synchronous active-low reset
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin,
    input  wire       simd_mode,
    output reg  [7:0] sum,
    output reg        cout,       // 8-bit mode: carry out of bit 7 ; SIMD: high lane
    output reg        cout_lo     // SIMD mode : carry out of low lane (bit 3)
);
    reg [7:0] a_q, b_q;
    reg       cin_q, mode_q;
    wire [7:0] s_w;
    wire [1:0] co_w;

    always @(posedge clk) begin
        if (!rst_n) begin
            a_q <= 8'h00; b_q <= 8'h00; cin_q <= 1'b0; mode_q <= 1'b0;
            sum <= 8'h00; cout <= 1'b0; cout_lo <= 1'b0;
        end else begin
            a_q <= a; b_q <= b; cin_q <= cin; mode_q <= simd_mode;
            sum <= s_w; cout <= co_w[1]; cout_lo <= co_w[0];
        end
    end

    simd_adder_core #(.SLICE(4), .NSLICE(2)) u_core (
        .a(a_q), .b(b_q), .cin(cin_q), .simd_mode(mode_q),
        .sum(s_w), .cout_lane(co_w));
endmodule

// Part-I top: registered 4-bit CLA (Fig. 1(i))
module cla_4bit_top (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output reg  [3:0] sum,
    output reg        cout
);
    reg [3:0] a_q, b_q; reg cin_q;
    wire [3:0] s_w; wire c_w, pg_w, gg_w;
    always @(posedge clk) begin
        if (!rst_n) begin a_q <= 0; b_q <= 0; cin_q <= 0; sum <= 0; cout <= 0; end
        else begin a_q <= a; b_q <= b; cin_q <= cin; sum <= s_w; cout <= c_w; end
    end
    cla_4bit u_cla (.a(a_q), .b(b_q), .cin(cin_q), .sum(s_w), .cout(c_w), .pg(pg_w), .gg(gg_w));
endmodule
