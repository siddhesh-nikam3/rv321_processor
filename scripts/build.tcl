# Vivado non-project build: synth -> place -> route -> bitstream.
# Run from the repo root:  vivado -mode batch -source scripts/build.tcl
set part xc7a35tcpg236-1
set top  basys3_top
set out  build

# Add each RTL file here as you write it.
set rtl_files {
    rtl/basys3_top.sv
    rtl/alu.sv
}

file mkdir $out

read_verilog -sv $rtl_files
read_xdc fpga/basys3.xdc

synth_design -top $top -part $part
opt_design
place_design
route_design

report_timing_summary -file $out/timing.rpt
report_utilization    -file $out/utilization.rpt

write_bitstream -force $out/$top.bit
