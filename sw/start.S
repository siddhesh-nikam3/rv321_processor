# Runs first: the CPU starts fetching at address 0.
    .section .text.start
    .globl _start
_start:
    la    sp, __stack_top        # stack starts at the top of data memory

    la    t0, __bss_start        # zero uninitialized globals
    la    t1, __bss_end
1:  bgeu  t0, t1, 2f
    sw    zero, 0(t0)
    addi  t0, t0, 4
    j     1b
2:
    call  main

    li    t0, 0x80000004         # main returned: report exit code (a0)
    sw    a0, 0(t0)
3:  j     3b                     # then stop here forever
