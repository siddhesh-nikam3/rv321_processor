module instructionmem (
    input logic clk,
    input logic [31:0] addr,
    output logic [31:0] instruction
);

    logic [31:0] memory [0:255];              // memory array with instructions   
    initial $readmemh("program.mem", memory); // loads instructions from a hex file
    assign instruction = memory[addr[9:2]];   // fetches instruction from memory based on addr
endmodule