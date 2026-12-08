/* Memory map for the rv32i core.
   IMEM: instruction memory, 1 KB at 0x00000000 (instructionmem.sv)
   DMEM: data memory,        1 KB at 0x10000000 (datamem.sv)
   datamem.sv only looks at addr[9:2], so 0x10000000 and 0x80000000
   both land in the same 1 KB. The first 16 bytes of DMEM are kept free
   because the I/O addresses (0x80000000, 0x80000004) land there. */
OUTPUT_ARCH("riscv")
ENTRY(_start)

MEMORY
{
    IMEM (rx) : ORIGIN = 0x00000000, LENGTH = 1K
    DMEM (rw) : ORIGIN = 0x10000010, LENGTH = 1K - 16
}

SECTIONS
{
    .text : {
        KEEP(*(.text.start))
        *(.text*)
    } > IMEM

    /* Constants, strings and initialized globals. The Makefile copies these
       into data.mem, which datamem.sv loads at startup. */
    .rodata : { *(.rodata*) *(.srodata*) } > DMEM
    .data   : { *(.data*) *(.sdata*) }     > DMEM

    .bss : {
        __bss_start = .;
        *(.bss*) *(.sbss*) *(COMMON)
        . = ALIGN(4);
        __bss_end = .;
    } > DMEM

    __stack_top = ORIGIN(DMEM) + LENGTH(DMEM);
}
