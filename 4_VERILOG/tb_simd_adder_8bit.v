// ============================================================================
// tb_simd_adder_8bit.v : self-checking testbench
//  1. exhaustive combinational check of cla_4bit (512 vectors)
//  2. directed corner vectors through the registered top in both modes
//  3. exhaustive check of the registered top: 2 modes x 256 x 256 x 2 = 262144
//     vectors, pipelined (one new vector per clock, result checked 2 cycles later)
// ============================================================================
`timescale 1ns/1ps
module tb_simd_adder_8bit;
    // ---------------- 1. cla_4bit exhaustive ----------------
    reg  [3:0] ta, tb; reg tc;
    wire [3:0] ts; wire tco, tpg, tgg;
    cla_4bit u4 (.a(ta), .b(tb), .cin(tc), .sum(ts), .cout(tco), .pg(tpg), .gg(tgg));

    // ---------------- DUT: registered SIMD adder ----------------
    reg clk = 0, rst_n = 0;
    reg [7:0] a = 0, b = 0; reg cin = 0, mode = 0;
    wire [7:0] sum; wire cout, cout_lo;
    simd_adder_8bit dut (.clk(clk), .rst_n(rst_n), .a(a), .b(b), .cin(cin),
                         .simd_mode(mode), .sum(sum), .cout(cout), .cout_lo(cout_lo));
    always #5 clk = ~clk;                 // 100 MHz in simulation

    integer errors = 0, checks = 0, i;

    // golden model
    function [9:0] golden;               // {cout_lo, cout, sum}
        input [7:0] x, y; input c, m;
        reg [4:0] lo, hi; reg [8:0] full;
        begin
            if (!m) begin
                full = x + y + c;
                lo   = x[3:0] + y[3:0] + c;
                golden = {lo[4], full[8], full[7:0]};
            end else begin
                lo = x[3:0] + y[3:0] + c;
                hi = x[7:4] + y[7:4];
                golden = {lo[4], hi[4], hi[3:0], lo[3:0]};
            end
        end
    endfunction

    // 2-deep scoreboard for the pipelined check
    reg [9:0] exp_q [0:2]; reg vld_q [0:2];
    always @(posedge clk) begin
        if (vld_q[2]) begin
            checks = checks + 1;
            if ({cout_lo, cout, sum} !== exp_q[2]) begin
                errors = errors + 1;
                if (errors < 10)
                    $display("MISMATCH t=%0t got {lo=%b co=%b s=%h} exp {lo=%b co=%b s=%h}",
                             $time, cout_lo, cout, sum, exp_q[2][9], exp_q[2][8], exp_q[2][7:0]);
            end
        end
    end

    task apply; input [7:0] x, y; input c, m; begin
        @(negedge clk);
        a = x; b = y; cin = c; mode = m;
        exp_q[0] = golden(x, y, c, m); vld_q[0] = 1;
    end endtask
    always @(posedge clk) begin
        exp_q[2] <= exp_q[1]; vld_q[2] <= vld_q[1];
        exp_q[1] <= exp_q[0]; vld_q[1] <= vld_q[0];
    end

    task directed; input [7:0] x, y; input c, m; input [8*40-1:0] name; begin
        apply(x, y, c, m);
        repeat (2) @(posedge clk); #1;
        $display("%-34s mode=%0d a=%h b=%h cin=%b -> sum=%h cout=%b cout_lo=%b",
                 name, m, x, y, c, sum, cout, cout_lo);
    end endtask

    initial begin
        $dumpfile("tb_simd_adder_8bit.vcd");
        $dumpvars(0, tb_simd_adder_8bit);
        vld_q[0] = 0; vld_q[1] = 0; vld_q[2] = 0;
        // ---- 1. cla_4bit exhaustive
        for (i = 0; i < 512; i = i + 1) begin
            {tc, tb, ta} = i; #1;
            if ({tco, ts} !== ta + tb + tc) begin
                errors = errors + 1;
                $display("CLA4 MISMATCH a=%h b=%h c=%b -> %b%h", ta, tb, tc, tco, ts);
            end
        end
        $display("cla_4bit exhaustive: 512 vectors checked, errors so far = %0d", errors);

        // ---- 2. directed corner cases
        repeat (2) @(posedge clk); rst_n = 1;
        directed(8'hFF, 8'h01, 0, 0, "8b : FF+01 full carry chain");
        directed(8'hFF, 8'h00, 1, 0, "8b : FF+00+cin (spec worst case)");
        directed(8'h0F, 8'h01, 0, 0, "8b : 0F+01 carry into upper nibble");
        directed(8'h80, 8'h80, 0, 0, "8b : 80+80 overflow (cout)");
        directed(8'h7F, 8'h01, 0, 0, "8b : 7F+01 signed overflow");
        directed(8'hAA, 8'h55, 1, 0, "8b : AA+55+1 alternating propagate");
        directed(8'h00, 8'h00, 0, 0, "8b : 00+00");
        directed(8'hFF, 8'hFF, 1, 0, "8b : FF+FF+1 all generate");
        directed(8'hFF, 8'h01, 0, 1, "4x2: FF+01 carry must NOT cross");
        directed(8'hFF, 8'h00, 1, 1, "4x2: FF+00+cin lanes isolated");
        directed(8'h0F, 8'h01, 0, 1, "4x2: 0F+01 low lane overflow");
        directed(8'hF0, 8'h10, 0, 1, "4x2: F0+10 high lane overflow");
        directed(8'h88, 8'h88, 0, 1, "4x2: 88+88 both lanes overflow");
        directed(8'h97, 8'h25, 0, 1, "4x2: 9+2 | 7+5 independent");
        directed(8'hFF, 8'hFF, 1, 1, "4x2: FF+FF+1");
        directed(8'hFF, 8'h01, 0, 0, "mode switch back to 8b");
        $dumpoff;                       // keep the VCD small: directed section only

        // ---- 3. exhaustive pipelined check, both modes
        for (i = 0; i < 262144; i = i + 1)
            apply(i[7:0], i[15:8], i[16], i[17]);
        @(negedge clk); vld_q[0] = 0;
        repeat (4) @(posedge clk);
        $display("registered SIMD adder: %0d pipelined vectors checked", checks);
        if (errors == 0) $display("*** PASS : 0 errors ***");
        else             $display("*** FAIL : %0d errors ***", errors);
        $finish;
    end
endmodule
