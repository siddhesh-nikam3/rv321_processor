module cpu_top (
    input  logic        clk,
    input  logic        rst_n,
    output logic [31:0] pc,
    output logic [31:0] instruction

);

    // signals
    logic [4:0]  rd, rs1, rs2;
    logic        reg_write, alu_src, alu_a_src;
    logic [3:0]  alu_op;
    logic [1:0]  result_src;
    logic [31:0] imm;
    logic [31:0] rs1_data, rs2_data;
    logic [31:0] alu_a, alu_b, alu_result;
    logic [31:0] write_back;
    logic        mem_write;
    logic [31:0] mem_data;
    logic [2:0]  funct3;
    logic        branch, jump, jalr;
    logic        branch_taken;
    logic [31:0] next_pc;

    // 1. FETCH

    pc my_pc (
        .clk(clk),
        .reset(~rst_n),
        .next_pc(next_pc),          // chosen in section 7
        .current_pc(pc)
    );

    instructionmem my_instructionmem (
        .clk(clk),
        .addr(pc),
        .instruction(instruction)   // contains the instruction
    );

    // 2. DECODE

    decode my_decode (
        .instruction(instruction),  // Takes the instruction
        .opcode(),                  // operation type
        .funct3(funct3),            // operation selector
        .funct7(),                  // operation selector
        .rd(rd),                    // address to write to
        .rs1(rs1),                  // address 1 to read from
        .rs2(rs2),                  // address 2 to read from
        .reg_write(reg_write),      // write result to rd
        .alu_src(alu_src),          // is the second ALU input from rs2 or immediate?
        .alu_op(alu_op),            // ALU operation
        .alu_a_src(alu_a_src),      // is the first ALU input from rs1 or PC?
        .mem_read(),                // load from data memory
        .mem_write(mem_write),      // write to data memory
        .branch(branch),            // B-type: maybe jump to PC + imm
        .jump(jump),                // JAL: jump to PC + imm
        .jalr(jalr),                // JALR: jump to rs1 + imm
        .result_src(result_src),    // to rd: 00 = ALU, 01 = memory, 10 = PC + 4, 11 = immediate
        .imm_type(),                // 0 = I, 1 = S, 2 = B, 3 = U, 4 = J
        .imm(imm)                   // immediate from immgen
    );

    // 3. REGISTER FILE (read)

    regfile my_regfile (
        .clk(clk),
        .read_from_addr1(rs1),      // rs1
        .read_from_addr2(rs2),      // rs2
        .write_to_addr(rd),         // rd
        .write_data(write_back),    // data to write to rd
        .write_enable(reg_write),   // write enable
        .data_from_addr1(rs1_data), // data from rs1
        .data_from_addr2(rs2_data)  // data from rs2
    );
    
    // 4. EXECUTE (ALU)

    assign alu_a = alu_a_src ? pc  : rs1_data; // either uses PC or        rs1_data as input
    assign alu_b = alu_src   ? imm : rs2_data; // either uses immediate or rs2_data as input

    alu my_alu (
        .a(alu_a),                  // first input
        .b(alu_b),                  // second input
        .operation(alu_op),         // operation selector
        .result(alu_result)         // result of the operation
    );

    // branch taken? (decode picked SUB / SLT / SLTU for the compare)
    always_comb begin
        case (funct3)
            3'b000:  branch_taken = (alu_result == 0);  // BEQ
            3'b001:  branch_taken = (alu_result != 0);  // BNE
            3'b100:  branch_taken = (alu_result == 1);  // BLT
            3'b101:  branch_taken = (alu_result == 0);  // BGE
            3'b110:  branch_taken = (alu_result == 1);  // BLTU
            3'b111:  branch_taken = (alu_result == 0);  // BGEU
            default: branch_taken = 0;
        endcase
    end
    
    // 5. MEMORY (later: data memory for lw/sw)
    datamem my_datamem (
        .clk(clk),
        .addr(alu_result),          // address to read/write
        .write_enable(mem_write),   // store when mem_write = 1
        .write_data(rs2_data),     // data to write (if write_enable)
        .funct3(funct3),            // load/store size
        .read_data(mem_data)        // data read from memory
    );


    // 6. WRITE BACK

    always_comb begin
        case (result_src)
            2'b00:   write_back = alu_result;
            2'b01:   write_back = mem_data;   // memory data
            2'b10:   write_back = pc + 4;
            2'b11:   write_back = imm;
            default: write_back = alu_result;
        endcase
    end

    // 7. NEXT PC

    always_comb begin
        if (jalr)
            next_pc = alu_result & ~32'd1;      // rs1 + imm, bit 0 cleared
        else if (jump || (branch && branch_taken))
            next_pc = pc + imm;                 // JAL or taken branch
        else
            next_pc = pc + 4;                   // next instruction
    end

endmodule

