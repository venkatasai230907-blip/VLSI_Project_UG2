// ============================================================================
// fpga_top.v : board wrapper for the SIMD 8-bit adder (Part III)
//   Target  : Real Digital Boolean Board (Spartan-7 XC7S50-CSGA324-1), 100 MHz oscillator (F14).
//             Pin names are generic; only boolean.xdc is board specific (basys3.xdc also provided).
//   Buttons : btnC = BTN0, btnU = BTN1, btnL = BTN2, btnR = BTN3
//
//   Manual mode (test_mode = 0, default after reset)
//     SW[7:0]  = A          SW[15:8] = B
//     BTN1     = Cin (held = 1)
//     BTN3     = toggles SIMD_MODE (debounced, LED10 shows it)
//     LED[7:0] = SUM        LED8 = COUT      LED9 = COUT_LO
//
//   Scope test mode (BTN2 toggles, LED11 shows it)
//     The stimulus generator applies the spec vector every adder clock:
//       A = 8'hFF, B = 8'h00, Cin toggles 0,1,0,1 ...  (A=0xF, B=0x0 per lane)
//     so SUM[7] toggles every cycle in 8-bit mode and stays at 1 in SIMD mode.
//     Adder clock = 100 MHz / 2^(DIV+1), DIV chosen with SW[3:0] (0..15)
//       e.g. SW[3:0]=0 -> 50 MHz, 3 -> 6.25 MHz, 9 -> 97.7 kHz
//
//   PmodA (scope, registered outputs) : SUM[7:0]
//   PmodB (scope)
//     pin1 = adder clock           pin2 = Cin after the input register
//     pin3 = COUT (registered)     pin4 = COUT_LO (registered)
//     pin7 = SUM7 combinational (input reg -> adder -> pad, no output reg)
//     pin8 = SIMD_MODE             pin9 = test_mode    pin10 = trigger (Cin rising)
//   BTN0 = synchronous reset
// ============================================================================
`timescale 1ns/1ps
module fpga_top (
    input  wire        clk100,
    input  wire [15:0] sw,
    input  wire        btnC, btnU, btnL, btnR,
    output wire [15:0] led,
    output wire [7:0]  ja,
    output wire [7:0]  jb
);
    // ---------------- reset synchroniser ----------------
    reg [1:0] rst_sync = 2'b11;
    always @(posedge clk100) rst_sync <= {rst_sync[0], btnC};
    wire rst = rst_sync[1];

    // ---------------- button synchronisers + debouncers ----------------
    wire u_lvl, l_pulse, r_pulse;
    debounce #(.N(20)) dbU (.clk(clk100), .btn(btnU), .level(u_lvl), .rise());
    debounce #(.N(20)) dbL (.clk(clk100), .btn(btnL), .level(),      .rise(l_pulse));
    debounce #(.N(20)) dbR (.clk(clk100), .btn(btnR), .level(),      .rise(r_pulse));

    reg simd_mode = 1'b0, test_mode = 1'b0;
    always @(posedge clk100) begin
        if (rst) begin simd_mode <= 1'b0; test_mode <= 1'b0; end
        else begin
            if (r_pulse) simd_mode <= ~simd_mode;
            if (l_pulse) test_mode <= ~test_mode;
        end
    end

    // ---------------- adder clock enable (no derived clocks) ----------------
    // A single 100 MHz clock domain; the adder registers advance on 'ce'.
    // In manual mode the adder runs every 100 MHz cycle.
    reg [15:0] div_cnt = 16'd0;
    reg        ce = 1'b0, aclk = 1'b0;
    wire [3:0] div_sel = sw[3:0];
    wire [15:0] div_mask = (16'd1 << div_sel) - 16'd1;   // count 0 .. 2^DIV-1
    always @(posedge clk100) begin
        if (rst) begin div_cnt <= 0; ce <= 1'b0; aclk <= 1'b0; end
        else if (!test_mode) begin ce <= 1'b1; aclk <= ~aclk; div_cnt <= 0; end
        else if ((div_cnt & div_mask) == div_mask) begin
            div_cnt <= 0; aclk <= ~aclk; ce <= aclk;     // one ce per full aclk period
        end else begin
            div_cnt <= div_cnt + 16'd1; ce <= 1'b0;
        end
    end

    // ---------------- stimulus ----------------
    reg tcin = 1'b0;
    always @(posedge clk100) if (rst) tcin <= 1'b0; else if (ce && test_mode) tcin <= ~tcin;

    wire [7:0] a_in   = test_mode ? 8'hFF : sw[7:0];
    wire [7:0] b_in   = test_mode ? 8'h00 : sw[15:8];
    wire       cin_in = test_mode ? tcin  : u_lvl;

    // ---------------- DUT: registered SIMD adder with clock enable ----------------
    reg  [7:0] a_q = 0, b_q = 0;
    reg        cin_q = 0, mode_q = 0;
    reg  [7:0] sum_q = 0;
    reg        cout_q = 0, cout_lo_q = 0;
    wire [7:0] s_w;
    wire [1:0] co_w;

    simd_adder_core #(.SLICE(4), .NSLICE(2)) u_core (
        .a(a_q), .b(b_q), .cin(cin_q), .simd_mode(mode_q), .sum(s_w), .cout_lane(co_w));

    always @(posedge clk100) begin
        if (rst) begin
            a_q <= 0; b_q <= 0; cin_q <= 0; mode_q <= 0; sum_q <= 0; cout_q <= 0; cout_lo_q <= 0;
        end else if (ce) begin
            a_q <= a_in; b_q <= b_in; cin_q <= cin_in; mode_q <= simd_mode;
            sum_q <= s_w; cout_q <= co_w[1]; cout_lo_q <= co_w[0];
        end
    end

    reg cin_d = 0;
    always @(posedge clk100) cin_d <= cin_q;

    // heartbeat (~1.5 Hz)
    reg [25:0] hb = 0;
    always @(posedge clk100) hb <= hb + 26'd1;

    assign led = {hb[25], 3'b000, test_mode, simd_mode, cout_lo_q, cout_q, sum_q};
    assign ja  = sum_q;
    assign jb  = {cin_q & ~cin_d, test_mode, mode_q, s_w[7], cout_lo_q, cout_q, cin_q, aclk};
endmodule

// Two-flop synchroniser + counter debouncer; 'rise' is a one-cycle pulse.
module debounce #(parameter integer N = 20) (
    input  wire clk, input wire btn,
    output reg  level = 1'b0, output wire rise
);
    reg [1:0] s = 2'b00;
    reg [N-1:0] cnt = 0;
    reg level_d = 1'b0;
    always @(posedge clk) begin
        s <= {s[0], btn};
        if (s[1] == level) cnt <= 0;
        else begin
            cnt <= cnt + 1'b1;
            if (&cnt) begin level <= s[1]; cnt <= 0; end
        end
        level_d <= level;
    end
    assign rise = level & ~level_d;
endmodule
