# Part III: FPGA implementation and oscilloscope test

## Files

| File | Purpose |
|---|---|
| `../4_VERILOG/cla_4bit.v` | 4-bit carry-lookahead adder (generate/propagate, carry equations, sum) |
| `../4_VERILOG/simd_adder_8bit.v` | `simd_adder_core` (two `cla_4bit` + carry-gating), registered `simd_adder_8bit`, registered `cla_4bit_top` |
| `../4_VERILOG/tb_simd_adder_8bit.v` | Self-checking testbench: 512 exhaustive 4-bit cases, directed cases, 262,144 pipelined 8-bit and SIMD cases |
| `../4_VERILOG/fpga_top.v` | Board wrapper: switches/buttons/LEDs, debouncers, clock-enable divider, scope test mode, Pmod outputs |
| `../4_VERILOG/tb_fpga_top.v` | Testbench for the wrapper (manual mode, both SIMD modes, scope test mode) |
| `boolean.xdc` | Pin and timing constraints for the course's Real Digital Boolean Board (Spartan-7 XC7S50-CSGA324-1), pins taken from the CVEST handout |
| `build_vivado.tcl` | One-command Vivado batch flow: synthesis, implementation, timing/utilisation/power reports, bitstream |
| `yosys_*.rpt` | Generic Xilinx-7 synthesis statistics produced in this project with Yosys 0.33 |

The course board is the **Real Digital Boolean Board** (Spartan-7 XC7S50-CSGA324-1, 100 MHz oscillator on F14). All pins in `boolean.xdc` come from the handout *Boolean Board and Vivado* (slides 6, 8 and 9).

## Simulation (no board needed)

```
cd 4_VERILOG
iverilog -g2005 -o sim.vvp tb_simd_adder_8bit.v simd_adder_8bit.v cla_4bit.v && vvp sim.vvp
iverilog -g2005 -o fpga.vvp tb_fpga_top.v fpga_top.v simd_adder_8bit.v cla_4bit.v && vvp fpga.vvp
gtkwave tb_simd_adder_8bit.vcd      # waveforms for the report
```

Both testbenches print `PASS: ... 0 errors` (results from this project's run are in the report).

## Build (Vivado 2020.2 or newer, part xc7s50csga324-1)

```
cd 5_FPGA
vivado -mode batch -source build_vivado.tcl
```

If the folder is inside OneDrive, pause OneDrive sync first (or copy `4_VERILOG` and `5_FPGA` to a local folder such as `C:\vlsi_build`): OneDrive locks Vivado's `.Xil` scratch folder and synthesis aborts.

Outputs go to `5_FPGA/out/`:

* `fpga_top.bit`
* `timing_summary.rpt` (WNS at 100 MHz)
* `adder_reg2reg.rpt` (the a_q→sum_q path through the adder)
* `post_synth_util.rpt`
* `util_hier.rpt`
* `power.rpt`

Program the board with Hardware Manager, using Open target, then Program device.

## Controls

| Control | Function |
|---|---|
| SW[7:0] | A (manual mode); SW[3:0] also selects the adder clock divider in scope test mode |
| SW[15:8] | B |
| BTN1 (hold) | Cin = 1 |
| BTN3 | Toggle SIMD_MODE (LED10 on = two 4-bit adds) |
| BTN2 | Toggle scope test mode (LED11 on) |
| BTN0 | Synchronous reset |
| LED[7:0] | SUM |
| LED8 | COUT (8-bit carry, or upper-lane carry in SIMD mode) |
| LED9 | COUT_LO (lower-lane carry) |
| LED15 | Heartbeat |

### Manual check list (fill in from the board)

| SW[15:8] B | SW[7:0] A | BTN1 | SIMD | Expected LED[9:0] (COUT_LO COUT SUM) |
|---|---|---|---|---|
| 0x00 | 0xFF | released | 0 | 0 0 1111 1111 |
| 0x00 | 0xFF | held | 0 | 1 1 0000 0000 |
| 0x00 | 0xFF | held | 1 | 1 0 1111 0000 |
| 0x01 | 0x0F | released | 0 | 1 0 0001 0000 |
| 0x01 | 0x0F | released | 1 | 1 0 0000 0000 |
| 0x88 | 0x88 | released | 1 | 1 1 0000 0000 |
| 0x35 | 0x27 | held | 0 | 0 0 0101 1101 (0x27 + 0x35 + 1 = 0x5D) |

COUT_LO is the carry out of bit 3 in both modes.

## Oscilloscope procedure

The aim is to see on the scope the same spec vector used in SPICE: A = 0xFF, B = 0x00, Cin toggling.

1. **Set up the board.** Program the board. Press BTN0. Press BTN2 so that LED11 comes on (scope test mode). Set SW[3:0] = 0011, which gives an adder clock of 100 MHz / 2^4 = 6.25 MHz. Use 1001 (97.7 kHz) if your scope bandwidth is low.
2. **Connect the probes.** Use 10× probes, as follows:
   * CH1 → PmodB pin 1, FPGA pin B15 (adder clock)
   * CH2 → PmodB pin 2, A15 (Cin after the input register)
   * CH3 → PmodA pin 10, C14 (SUM7, registered)
   * CH4 → PmodB pin 3, B16 (COUT, registered)
   * Trigger on CH2 rising, or on PmodB pin 10 (B18), which pulses once per Cin rising edge.
   * Ground clips go on a Pmod GND hole (pins 5 and 11).
3. **Check 8-bit mode (LED10 off).** CH2 toggles every adder cycle. SUM7 and COUT follow one adder-clock cycle later (the output register), with SUM7 = NOT COUT. Measure the delay from the CH1 rising edge to the CH3 edge. This is the FPGA clk→Q + output-buffer delay, typically a few ns on a 7-series FPGA.
4. **Check SIMD mode (press BTN3, LED10 on).**
   * SUM7 stays high and COUT stays low: the carry is blocked between the lanes, which is the hardware proof of carry isolation.
   * Move CH4 to PmodB pin 4, A16 (COUT_LO). It now toggles with Cin, because the lower lane still sees 0xF + 0x0 + Cin.
5. **Measure the combinational delay.**
   * Put CH3 on PmodB pin 7, B17. This is SUM7 straight from the adder logic (input register → LUTs → pad, no output register).
   * Measure CH2 edge → CH3 edge in 8-bit mode, then in SIMD mode (this pin stays at 1 in SIMD mode).
   * The FPGA routing delay and the pad delay dominate this time. Compare it with `adder_reg2reg.rpt` from Vivado.
6. **Record the results.** Capture screenshots for the report: clock, Cin, SUM7, COUT in mode 0 and mode 1. Use a title or label like `CVSaiJaswanth-2025102022-Q3-2`.

## Yosys synthesis results (generic Xilinx 7-series mapping, run in this project)

| Design | LUTs | FFs | MUXF7/F8 | Notes |
|---|---|---|---|---|
| `cla_4bit_top` (registered 4-bit CLA) | 6 (2 LUT4, 1 LUT5, 3 LUT6) | 14 | 0 | 9 input + 5 output registers |
| `simd_adder_8bit` (registered SIMD adder) | 17 (2 LUT3, 6 LUT4, 1 LUT5, 8 LUT6) | 28 | 3 / 1 | 18 input + 10 output registers |
| `fpga_top` (complete wrapper) | 124 | 149 | 3 / 1 | +30 CARRY4 for the debounce/divider/heartbeat counters |

Vivado 2026.1 was run on the laptop for this project: 66 LUTs, 149 FFs, WNS +4.980 ns at 100 MHz, 0.121 W total on-chip power post-implementation (reports in `out/`). Quote these for the board; the Yosys numbers above are a cross-check.

## Board results (lab, Keysight EDUX1052A oscilloscope)

| Capture | What it shows | Report figure |
|---|---|---|
| 8-bit mode, CH1 Cin (PmodB 2), CH2 COUT (B16) | COUT is the complement of the registered Cin (one-cycle register delay), 195.31 kHz, 3.3 V swing | Fig. 16a |
| SIMD mode, CH2 COUT (B16), Cin at 762.95 Hz (SW[3:0] = 1111) | COUT flat at 0 V: carry isolation in hardware | Fig. 16b |
| Board photo | LED10 (SIMD) and LED11 (scope mode) on, LED8 (COUT) off | Fig. 16c |

COUT_LO (PmodB pin 4, A16) could not be captured cleanly; the report states this. Photos: `../6_FIGURES/fpga_hardware/`.
