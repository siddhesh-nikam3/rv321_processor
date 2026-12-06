# Program the Basys 3 over USB/JTAG (volatile, lost on power cycle).
# Run from the repo root:  vivado -mode batch -source scripts/program.tcl
set bit build/basys3_top.bit

open_hw_manager
connect_hw_server
open_hw_target

set dev [lindex [get_hw_devices xc7a35t*] 0]
current_hw_device $dev
set_property PROGRAM.FILE $bit $dev
program_hw_devices $dev

close_hw_target
disconnect_hw_server
close_hw_manager
