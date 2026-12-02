# 4_VERILOG: Part III design and testbenches

| File | What it is |
|---|---|
| `cla_4bit.v` | 4-bit carry-lookahead adder (generate, propagate, carry equations, sum) |
| `simd_adder_8bit.v` | two `cla_4bit` + carry-gating, with input and output registers |
| `fpga_top.v` | Boolean Board wrapper: switches, buttons, LEDs, debouncers, clock divider, scope-test mode |
| `tb_simd_adder_8bit.v` | self-checking testbench (exhaustive 4-bit, directed and 262,144 8-bit/SIMD cases) |
| `tb_fpga_top.v` | testbench of the board wrapper |
| `tb_simd_adder_8bit.vcd` | waveform dump for GTKWave (created when you run the testbench) |

```
iverilog -o sim.vvp tb_simd_adder_8bit.v simd_adder_8bit.v cla_4bit.v && vvp sim.vvp
iverilog -o fpga.vvp tb_fpga_top.v fpga_top.v simd_adder_8bit.v cla_4bit.v && vvp fpga.vvp
gtkwave tb_simd_adder_8bit.vcd
```
Both print `PASS ... 0 errors`.
