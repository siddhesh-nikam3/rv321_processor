// Simple I/O for programs on the rv32i core.
// In simulation, sim_tb.sv watches these addresses and prints what is stored.
#ifndef IO_H
#define IO_H

#define OUT   (*(volatile unsigned int *)0x80000000)   // print a value
#define EXIT  (*(volatile unsigned int *)0x80000004)   // end the program

#endif
