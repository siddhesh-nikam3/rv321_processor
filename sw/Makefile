# Build C for the rv32i core and run it in simulation.
#
#   make          compile main.c -> program.mem + data.mem (+ build/program.dis)
#   make run      compile, then simulate on cpu_top (prints OUT / EXIT)
#   make asmtest  run the hand-written instruction test (asm_test.mem)
#   make clean
#
# Needs: RISC-V GCC, Python 3, Icarus Verilog (iverilog).

# Mac (Homebrew) uses riscv64-unknown-elf-, the Windows xPack build uses riscv-none-elf-
CROSS  ?= $(if $(shell command -v riscv64-unknown-elf-gcc 2>/dev/null),riscv64-unknown-elf-,riscv-none-elf-)
PYTHON ?= $(if $(shell command -v python3 2>/dev/null),python3,python)

CC      := $(CROSS)gcc
OBJCOPY := $(CROSS)objcopy
OBJDUMP := $(CROSS)objdump

CFLAGS  := -march=rv32i -mabi=ilp32 -O1 -ffreestanding -nostdlib -nostartfiles -Wall
LDFLAGS := -T link.ld -lgcc

SRCS := start.S main.c
RTL  := $(filter-out ../rtl/basys3_top.sv,$(wildcard ../rtl/*.sv))

.PHONY: all run asmtest clean
all: program.mem data.mem

build/program.elf: $(SRCS) io.h link.ld
	mkdir -p build
	$(CC) $(CFLAGS) $(SRCS) $(LDFLAGS) -o $@
	$(OBJDUMP) -d $@ > build/program.dis

build/program.bin: build/program.elf
	$(OBJCOPY) -O binary -j .text $< $@

program.mem: build/program.bin bin2mem.py
	$(PYTHON) bin2mem.py $< $@

# globals / constants / strings -> data memory (image starts 0x10 into it)
build/data.bin: build/program.elf
	$(OBJCOPY) -O binary -j .rodata -j .data $< $@

data.mem: build/data.bin bin2mem.py
	$(PYTHON) bin2mem.py $< $@ 0x10

build/sim.vvp: $(RTL) sim_tb.sv
	mkdir -p build
	iverilog -g2012 -o $@ $(RTL) sim_tb.sv

run: program.mem data.mem build/sim.vvp
	vvp -n build/sim.vvp

asmtest: build/sim.vvp
	cp asm_test.mem program.mem
	$(PYTHON) -c "open('data.mem','w').write('00000000\\n'*256)"
	vvp -n build/sim.vvp

clean:
	rm -rf build
