# rv32i_processor
#   make bit    Vivado build  -> build/basys3_top.bit
#   make prog   program the Basys 3 over USB
#   make        bit + prog
#   make clean

VIVADO ?= vivado

.PHONY: all bit prog clean
all: bit prog

build/basys3_top.bit: $(wildcard rtl/*.sv) fpga/basys3.xdc scripts/build.tcl
	mkdir -p build
	$(VIVADO) -mode batch -nojournal -log build/build.log -source scripts/build.tcl

bit: build/basys3_top.bit

prog: build/basys3_top.bit
	$(VIVADO) -mode batch -nojournal -log build/prog.log -source scripts/program.tcl

clean:
	rm -rf build .Xil *.jou *.log
