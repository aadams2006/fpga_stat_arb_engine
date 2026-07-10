# Usage:
# vivado -mode batch -source scripts/synth_vivado.tcl -tclargs <part>
# Example part for an Arty A7-35T: xc7a35ticsg324-1L
set part_name [lindex $argv 0]
if {$part_name eq ""} {
  set part_name "xc7a35ticsg324-1L"
}

read_verilog -sv [glob rtl/*.sv]
synth_design -top fpga_stat_arb_top -part $part_name
create_clock -name clk -period 10.000 [get_ports clk]
report_timing_summary -file build/timing_summary.rpt
report_utilization -file build/utilization.rpt
write_checkpoint -force build/post_synth.dcp
puts "Synthesis complete for $part_name"
