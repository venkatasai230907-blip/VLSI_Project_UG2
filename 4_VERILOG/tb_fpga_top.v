// tb_fpga_top.v : checks the board wrapper (manual mode + scope test mode)
`timescale 1ns/1ps
module tb_fpga_top;
    reg clk = 0; always #5 clk = ~clk;
    reg [15:0] sw = 0; reg btnC = 1, btnU = 0, btnL = 0, btnR = 0;
    wire [15:0] led; wire [7:0] ja, jb;
    fpga_top dut (.clk100(clk), .sw(sw), .btnC(btnC), .btnU(btnU), .btnL(btnL), .btnR(btnR),
                  .led(led), .ja(ja), .jb(jb));
    defparam dut.dbU.N = 3; defparam dut.dbL.N = 3; defparam dut.dbR.N = 3;
    integer err = 0, i, j, k;
    task press_r; begin btnR = 1; repeat (20) @(posedge clk); btnR = 0; repeat (20) @(posedge clk); end endtask
    task press_l; begin btnL = 1; repeat (20) @(posedge clk); btnL = 0; repeat (20) @(posedge clk); end endtask
    task chk(input [7:0] a, input [7:0] b, input c, input m);
        reg [8:0] s; reg [4:0] lo, hi; reg [7:0] es; reg ec, el;
        begin
            sw = {b, a}; btnU = c; repeat (20) @(posedge clk);
            lo = a[3:0] + b[3:0] + c; hi = a[7:4] + b[7:4];
            s = a + b + c;
            es = m ? {hi[3:0], lo[3:0]} : s[7:0]; ec = m ? hi[4] : s[8]; el = lo[4];
            if (led[7:0] !== es || led[8] !== ec || led[9] !== el) begin
                err = err + 1;
                $display("ERR a=%h b=%h c=%b m=%b : got %h %b %b exp %h %b %b", a, b, c, m, led[7:0], led[8], led[9], es, ec, el);
            end
        end endtask
    initial begin
        $dumpfile("tb_fpga_top.vcd"); $dumpvars(0, tb_fpga_top);
        repeat (5) @(posedge clk); btnC = 0; repeat (5) @(posedge clk);
        for (k = 0; k < 2; k = k + 1) begin
            for (i = 0; i < 256; i = i + 17) for (j = 0; j < 256; j = j + 23) begin chk(i, j, 0, k); chk(i, j, 1, k); end
            chk(8'hFF, 8'h00, 1, k); chk(8'hFF, 8'h01, 0, k); chk(8'h0F, 8'h01, 0, k);
            if (k == 0) press_r;
        end
        if (led[10] !== 1) begin err = err + 1; $display("ERR simd led"); end
        press_r;                               // back to 8-bit mode
        // scope test mode at DIV = 2 (12.5 MHz): sum7 must toggle every adder cycle
        sw = 16'h0002; press_l;
        repeat (40) @(posedge clk);
        // registered sum must equal FF + 00 + cin_q delayed by one adder cycle
        repeat (200) @(posedge clk);
        $display("test-mode snapshot: sum=%h cout=%b", ja, jb[2]);
        if (!((ja == 8'hFF && jb[2] == 0) || (ja == 8'h00 && jb[2] == 1))) begin err = err + 1; $display("ERR test mode"); end
        press_r;   // SIMD in test mode: sum stays FF or F0 with cout_lo
        repeat (200) @(posedge clk);
        $display("test-mode SIMD snapshot: sum=%h cout=%b cout_lo=%b", ja, jb[2], jb[3]);
        if (ja[7:4] !== 4'hF || jb[2] !== 0) begin err = err + 1; $display("ERR test mode simd"); end
        if (err == 0) $display("PASS: fpga_top 0 errors"); else $display("FAIL: %0d errors", err);
        $finish;
    end
endmodule
