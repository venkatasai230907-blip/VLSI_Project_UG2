# 1_SPICE: every ngspice simulation in the report

Open a terminal **inside one of the question folders** and run `ngspice <deck>.cir`.
Every deck includes its models and netlists from `../lib/`, so keep the folder structure as it is.
`_sch` = schematic netlist, `_pex` = post-layout netlist extracted from the Magic layout.

| Folder | Deck | What it shows |
|---|---|---|
| `Q1-1_DFF` | `dff_waveform.cir` | D, CLK and Q waveform of the flip-flop |
| | `dff_setup_check.cir`, `dff_hold_check.cir` | three flip-flops with D changing safely, at the setup/hold limit and too close to the clock: prints tcq and the final Q |
| `Q1-2_CLA4_delay` | `cla4_spec_vector_sch/pex.cir` | spec vector A=1111, B=0000, Cin toggling; prints `tphl_s0` ... `tplh_cout` |
| | `cla4_worst_case_search_sch/pex.cir` | all 4,608 single-input transitions (slow: run with `ngspice -b`) |
| `Q1-5_registered_CLA` | `reg_waveform_sch/pex.cir` | DFF -> CLA -> DFF, outputs one clock after the inputs |
| | `reg_at_fmax_sch/pex.cir` | the circuit clocked at the simulated fmax (all outputs correct) |
| | `reg_power_sch/pex.cir` | random vectors at the same clock; prints the adder, flip-flop and load power |
| `Q2_SIMD_8bit` | `add8_baseline_sch/pex.cir` | plain 8-bit CLA (two 4-bit CLAs) |
| | `add8_simd_mode0_sch/pex.cir` | SIMD adder, SIMD=0 (one 8-bit add) |
| | `add8_simd_mode1_sch/pex.cir` | SIMD=1, Cin toggling: S7 and COUT stay flat (carry isolation) |
| | `add8_simd_mode1_b4toggle_sch/pex.cir` | SIMD=1, B4 toggling: delay of the upper 4-bit lane |
| | `gating_alternative_*_sch.cir` | the NOR2, AND2 and TG gating cells compared in section 5.1 |
| | `add8_power_10cycles_sch/pex.cir` | 10-cycle power run (SIMD mode 1, random vectors); prints the adder power |
| `lib` | `180nm.tech` | TSMC 180 nm model card |
| | `cells.lib` | transistor netlists of every gate and the DFF |
| | `cla4.sub`, `add8.sub`, `reg4.sub`, `simd_gate.sub`, `dffv.sub` | schematic netlists |
| | `*_pex.sub` | post-layout netlists (transistors + parasitic capacitors from Magic) |

In the mode-1 decks ngspice prints `measure ... out of interval` for S4–S7 and COUT. That is expected:
with SIMD=1 those outputs never switch, which is the carry isolation the deck checks.

After a deck finishes you can type e.g. `plot v(cin) v(s3)+2 v(cout)+4` at the ngspice prompt.
