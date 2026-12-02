## boolean.xdc : Real Digital Boolean Board (Spartan-7 XC7S50-CSGA324-1), constraints for fpga_top.v
## Pin LOCs from the course handout 'Boolean Board and Vivado' (CVEST, IIIT Hyderabad), slides 6, 8 and 9.
## Buttons: BTN0 = reset (btnC), BTN1 = Cin (btnU), BTN2 = scope test mode (btnL), BTN3 = SIMD_MODE (btnR)

set_property -dict { PACKAGE_PIN F14 IOSTANDARD LVCMOS33 } [get_ports clk100]
create_clock -name sys_clk -period 10.000 -waveform {0 5} [get_ports clk100]

set_property -dict { PACKAGE_PIN V2 IOSTANDARD LVCMOS33 } [get_ports {sw[0]}]
set_property -dict { PACKAGE_PIN U2 IOSTANDARD LVCMOS33 } [get_ports {sw[1]}]
set_property -dict { PACKAGE_PIN U1 IOSTANDARD LVCMOS33 } [get_ports {sw[2]}]
set_property -dict { PACKAGE_PIN T2 IOSTANDARD LVCMOS33 } [get_ports {sw[3]}]
set_property -dict { PACKAGE_PIN T1 IOSTANDARD LVCMOS33 } [get_ports {sw[4]}]
set_property -dict { PACKAGE_PIN R2 IOSTANDARD LVCMOS33 } [get_ports {sw[5]}]
set_property -dict { PACKAGE_PIN R1 IOSTANDARD LVCMOS33 } [get_ports {sw[6]}]
set_property -dict { PACKAGE_PIN P2 IOSTANDARD LVCMOS33 } [get_ports {sw[7]}]
set_property -dict { PACKAGE_PIN P1 IOSTANDARD LVCMOS33 } [get_ports {sw[8]}]
set_property -dict { PACKAGE_PIN N2 IOSTANDARD LVCMOS33 } [get_ports {sw[9]}]
set_property -dict { PACKAGE_PIN N1 IOSTANDARD LVCMOS33 } [get_ports {sw[10]}]
set_property -dict { PACKAGE_PIN M2 IOSTANDARD LVCMOS33 } [get_ports {sw[11]}]
set_property -dict { PACKAGE_PIN M1 IOSTANDARD LVCMOS33 } [get_ports {sw[12]}]
set_property -dict { PACKAGE_PIN L1 IOSTANDARD LVCMOS33 } [get_ports {sw[13]}]
set_property -dict { PACKAGE_PIN K2 IOSTANDARD LVCMOS33 } [get_ports {sw[14]}]
set_property -dict { PACKAGE_PIN K1 IOSTANDARD LVCMOS33 } [get_ports {sw[15]}]

set_property -dict { PACKAGE_PIN G1 IOSTANDARD LVCMOS33 } [get_ports {led[0]}]
set_property -dict { PACKAGE_PIN G2 IOSTANDARD LVCMOS33 } [get_ports {led[1]}]
set_property -dict { PACKAGE_PIN F1 IOSTANDARD LVCMOS33 } [get_ports {led[2]}]
set_property -dict { PACKAGE_PIN F2 IOSTANDARD LVCMOS33 } [get_ports {led[3]}]
set_property -dict { PACKAGE_PIN E1 IOSTANDARD LVCMOS33 } [get_ports {led[4]}]
set_property -dict { PACKAGE_PIN E2 IOSTANDARD LVCMOS33 } [get_ports {led[5]}]
set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } [get_ports {led[6]}]
set_property -dict { PACKAGE_PIN E5 IOSTANDARD LVCMOS33 } [get_ports {led[7]}]
set_property -dict { PACKAGE_PIN E6 IOSTANDARD LVCMOS33 } [get_ports {led[8]}]
set_property -dict { PACKAGE_PIN C3 IOSTANDARD LVCMOS33 } [get_ports {led[9]}]
set_property -dict { PACKAGE_PIN B2 IOSTANDARD LVCMOS33 } [get_ports {led[10]}]
set_property -dict { PACKAGE_PIN A2 IOSTANDARD LVCMOS33 } [get_ports {led[11]}]
set_property -dict { PACKAGE_PIN B3 IOSTANDARD LVCMOS33 } [get_ports {led[12]}]
set_property -dict { PACKAGE_PIN A3 IOSTANDARD LVCMOS33 } [get_ports {led[13]}]
set_property -dict { PACKAGE_PIN B4 IOSTANDARD LVCMOS33 } [get_ports {led[14]}]
set_property -dict { PACKAGE_PIN A4 IOSTANDARD LVCMOS33 } [get_ports {led[15]}]

set_property -dict { PACKAGE_PIN J2 IOSTANDARD LVCMOS33 } [get_ports btnC]
set_property -dict { PACKAGE_PIN J5 IOSTANDARD LVCMOS33 } [get_ports btnU]
set_property -dict { PACKAGE_PIN H2 IOSTANDARD LVCMOS33 } [get_ports btnL]
set_property -dict { PACKAGE_PIN J1 IOSTANDARD LVCMOS33 } [get_ports btnR]

## PmodA = SUM[7:0] (ja[0..3] = pins 1-4, ja[4..7] = pins 7-10)
## PmodB = scope signals (jb[0..3] = pins 1-4, jb[4..7] = pins 7-10); pins 5/11 = GND, 6/12 = 3V3
set_property -dict { PACKAGE_PIN B13 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {ja[0]}]
set_property -dict { PACKAGE_PIN A13 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {ja[1]}]
set_property -dict { PACKAGE_PIN B14 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {ja[2]}]
set_property -dict { PACKAGE_PIN A14 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {ja[3]}]
set_property -dict { PACKAGE_PIN E12 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {ja[4]}]
set_property -dict { PACKAGE_PIN D12 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {ja[5]}]
set_property -dict { PACKAGE_PIN C13 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {ja[6]}]
set_property -dict { PACKAGE_PIN C14 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {ja[7]}]
set_property -dict { PACKAGE_PIN B15 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {jb[0]}]
set_property -dict { PACKAGE_PIN A15 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {jb[1]}]
set_property -dict { PACKAGE_PIN B16 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {jb[2]}]
set_property -dict { PACKAGE_PIN A16 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {jb[3]}]
set_property -dict { PACKAGE_PIN B17 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {jb[4]}]
set_property -dict { PACKAGE_PIN A17 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {jb[5]}]
set_property -dict { PACKAGE_PIN C17 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {jb[6]}]
set_property -dict { PACKAGE_PIN B18 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12 } [get_ports {jb[7]}]

## asynchronous human inputs: no timing paths
set_false_path -from [get_ports {sw[*] btnC btnU btnL btnR}]
set_false_path -to   [get_ports {led[*]}]
# Pmod pins only drive the oscilloscope (no external flip-flop captures them, and in scope-test mode the
# adder only updates on the divided clock enable), so they are not timed against the 100 MHz clock.
set_false_path -to   [get_ports {ja[*] jb[*]}]

set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
