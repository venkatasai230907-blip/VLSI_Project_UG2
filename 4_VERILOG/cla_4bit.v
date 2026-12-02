// ============================================================================
// cla_4bit.v : 4-bit carry-lookahead adder (synthesizable, dataflow)
//   p_i = a_i ^ b_i , g_i = a_i & b_i
//   c_{i+1} = g_i | p_i & c_i   expanded fully so every carry depends only on
//   (g, p, c0) -> two-level logic, no ripple.  Mirrors the transistor design,
//   which uses t_i = a_i | b_i for the carry terms (identical result).
// ============================================================================
`timescale 1ns/1ps
module cla_4bit (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout,
    output wire       pg,     // group propagate  P[3:0]
    output wire       gg      // group generate   G[3:0]
);
    wire [3:0] p = a ^ b;
    wire [3:0] g = a & b;
    wire [4:0] c;

    assign c[0] = cin;
    assign c[1] = g[0] | (p[0] & c[0]);
    assign c[2] = g[1] | (p[1] & g[0]) | (p[1] & p[0] & c[0]);
    assign c[3] = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & c[0]);
    assign c[4] = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0])
                       | (p[3] & p[2] & p[1] & p[0] & c[0]);

    assign sum  = p ^ c[3:0];
    assign cout = c[4];
    assign pg   = &p;
    assign gg   = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0]);
endmodule
