# VLSI Design Course Project (Monsoon 2026)

**C V Sai Jaswanth, 2025102022** · IIIT Hyderabad, VLSI Design (Prof. Abhishek Srivastava)

Design, layout and FPGA implementation of a static CMOS 4-bit carry-lookahead adder (Kogge-Stone carry tree)
with registered I/O, and a SIMD-reconfigurable 8-bit adder, in 180 nm CMOS at 1.8 V.

**Report:** [`C V Sai Jaswanth 2025102022.pdf`](C%20V%20Sai%20Jaswanth%202025102022.pdf) (84 pages). The same PDF is submitted on Moodle.

## Key results (schematic / post-layout)

| Part | Result |
|---|---|
| I-1 Master-slave TG DFF | tclk-q 137 / 222 ps, setup 92 / 183 ps, hold -6.9 / -1 ps |
| I-2 4-bit CLA | handout vector 365.9 / 595.4 ps; true worst case (b1 -> S2) 447.8 / 630.9 ps |
| I-3 Layouts | all 6 blocks DRC clean |
| I-5/6 DFF -> CLA -> DFF | fmax 1.281 / 0.839 GHz; PDP 214.8 / 382.2 fJ |
| II SIMD 8-bit adder | post-layout delay penalty +27.2 ps (+3.05 %), power penalty +4.2 % |
| III Verilog | exhaustive testbench, 262,144 vectors, 0 errors |
| III Vivado (Spartan-7, Boolean Board) | 66 LUTs, 149 FFs, WNS +4.98 ns at 100 MHz, 0.121 W |
| III Board | 8-bit and SIMD modes checked on an oscilloscope (report Ch. 6) |

## Folders

| Folder | What is inside | Report |
|---|---|---|
| `1_SPICE/` | every ngspice deck, by question (`Q1-1_DFF`, `Q1-2_CLA4_delay`, `Q1-5_registered_CLA`, `Q2_SIMD_8bit`); `lib/` holds the 180 nm models and all netlists (schematic and extracted) | Ch. 4, 5 |
| `2_MAGIC_layouts/` | one folder per layout (`cla4`, `dff`, `reg4`, `simd_gate`, `add8_base`, `add8_simd`) and the SCN6M_DEEP tech file | Ch. 4, 5 |
| `4_VERILOG/` | Part III RTL and self-checking testbenches | Ch. 6 |
| `5_FPGA/` | Boolean Board constraints, Vivado build script, synthesis reports | Ch. 6 |
| `6_FIGURES/` | ngspice plots, Magic screenshots, stick diagrams, Vivado screenshots, board and scope photos | all |

Every folder has its own `README.md` with the exact commands.

## Tools

ngspice, Magic, Icarus Verilog and GTKWave (`sudo apt install ngspice magic iverilog gtkwave`),
and Vivado for `5_FPGA`.

## Quick start

```
cd 1_SPICE/Q1-2_CLA4_delay && ngspice cla4_spec_vector_sch.cir
cd 2_MAGIC_layouts/cla4 && magic -T ../SCN6M_DEEP.09.tech27 cla4
cd 4_VERILOG && iverilog -o sim.vvp tb_simd_adder_8bit.v simd_adder_8bit.v cla_4bit.v && vvp sim.vvp
cd 5_FPGA && vivado -mode batch -source build_vivado.tcl
```
