# build_vivado.tcl : non-project Vivado flow.  Run:  vivado -mode batch -source build_vivado.tcl
set part xc7s50csga324-1
set top  fpga_top
file mkdir out
read_verilog ../4_VERILOG/cla_4bit.v ../4_VERILOG/simd_adder_8bit.v ../4_VERILOG/fpga_top.v
read_xdc boolean.xdc
synth_design -top $top -part $part
report_utilization    -file out/post_synth_util.rpt
opt_design; place_design; phys_opt_design; route_design
report_timing_summary -max_paths 10 -file out/timing_summary.rpt
report_timing -from [get_cells a_q_reg*] -to [get_cells sum_q_reg*] -max_paths 5 -file out/adder_reg2reg.rpt
report_utilization -hierarchical -file out/util_hier.rpt
report_power -file out/power.rpt
write_bitstream -force out/$top.bit
puts "Bitstream: out/$top.bit"
