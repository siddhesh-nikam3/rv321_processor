module cpu_top (
    input  logic        clk,
    input  logic        rst_n,
    output logic [31:0] pc,
    output logic [31:0] instruction

);
    // 1. FETCH

    pc my_pc (
        .clk(clk),
        .reset(~rst_n),
        .next_pc(pc + 4), // temporarily set next pc to incremment by 4
        .current_pc(pc)
    );

    instructionmem my_instructionmem (
        .clk(clk),
        .addr(pc),
        .instruction(instruction) // contains the instruction
    );

    // 2. DECODE

    decode my_decode (
        .instruction(instruction),
        .opcode(),
        .rd(),
        .funct3(),
        .rs1(),
        .rs2(),
        .funct7(),
        .reg_write(),
        .alu_src(),
        .alu_op(),
        .alu_a_src(),
        .mem_read(),
        .mem_write(),
        .branch(),
        .jump(),
        .jalr(),
        .result_src(),
        .imm_type(),
        .imm()
    );

    // 3. REGISTER FILE (read)
    
    // 4. EXECUTE (ALU)
    
    // 5. MEMORY (later: data memory for lw/sw)

    // 6. WRITE BACK

    // 7. NEXT PC
    
endmodule

