// rv formatting:
// 6:0   opcode
// 11:7  rd
// 14:12 funct3
// 19:15 rs1
// 24:20 rs2
// 31:25 funct7w

// example: 0000000 00010 00001 000 00011 0110011

module decode (
    input  logic [31:0] instruction,

    output logic [6:0] opcode,      // instruction type
    output logic [4:0] rd,          // write_to_addr
    output logic [2:0] funct3,      // operation selector
    output logic [4:0] rs1,         // read_from_addr1
    output logic [4:0] rs2,         // read_from_addr2
    output logic [6:0] funct7,      // operation selector

    output logic       reg_write,   // write result to rd
    output logic       alu_src,     // 0 = rs2, 1 = immediate
    output logic [3:0] alu_op,      // ALU operation (matches alu.sv)
    output logic       alu_a_src,   // 0 = rs1, 1 = PC
    output logic       mem_read,    // load from data memory
    output logic       mem_write,   // store to data memory
    output logic       branch,      // B-type: maybe jump to PC + imm
    output logic       jump,        // JAL: jump to PC + imm
    output logic       jalr,        // JALR: jump to rs1 + imm
    output logic [1:0] result_src,  // to rd: 00 = ALU, 01 = memory, 10 = PC + 4, 11 = immediate
    output logic [2:0] imm_type,    // 0 = I, 1 = S, 2 = B, 3 = U, 4 = J
    output logic [31:0] imm         // immediate from immgen
);

    immgen my_immgen (
        .instruction(instruction),
        .imm_type(imm_type),
        .imm(imm)
    );

    // split instruction
    assign opcode = instruction[6:0];
    assign rd = instruction[11:7];
    assign funct3 = instruction[14:12];
    assign rs1 = instruction[19:15];
    assign rs2 = instruction[24:20];
    assign funct7 = instruction[31:25];

    // decoding the opcode 
    // 
    // formats: R, I, S, B, U
    always_comb begin
        reg_write = 0;          // do we write to rd?
        alu_src   = 0;          // 0 = rs2, 1 = immediate
        alu_op    = 4'b0000;    // alu operation
        alu_a_src  = 0;
        mem_read   = 0;
        mem_write  = 0;
        branch     = 0;
        jump       = 0;
        jalr       = 0;
        result_src = 2'b00;
        imm_type   = 3'd0;

        case (opcode)
            7'b0110011: begin // R-type
                reg_write = 1;
                alu_src   = 0;
                case (funct3)
                    3'b000: alu_op = funct7[5] ? 4'b0001 : 4'b0000; // SUB : ADD
                    3'b001: alu_op = 4'b0010;                       // SLL
                    3'b010: alu_op = 4'b0011;                       // SLT
                    3'b011: alu_op = 4'b0100;                       // SLTU
                    3'b100: alu_op = 4'b0101;                       // XOR
                    3'b101: alu_op = funct7[5] ? 4'b0111 : 4'b0110; // SRA : SRL
                    3'b110: alu_op = 4'b1000;                       // OR
                    3'b111: alu_op = 4'b1001;                       // AND
                endcase
            end

            7'b0010011: begin // I-type ALU
                reg_write = 1;
                alu_src   = 1;
                imm_type  = 3'd0; // I
                case (funct3)
                    3'b000: alu_op = 4'b0000;                       // ADDI (no SUBI)
                    3'b001: alu_op = 4'b0010;                       // SLLI
                    3'b010: alu_op = 4'b0011;                       // SLTI
                    3'b011: alu_op = 4'b0100;                       // SLTIU
                    3'b100: alu_op = 4'b0101;                       // XORI
                    3'b101: alu_op = funct7[5] ? 4'b0111 : 4'b0110; // SRAI : SRLI
                    3'b110: alu_op = 4'b1000;                       // ORI
                    3'b111: alu_op = 4'b1001;                       // ANDI
                endcase
            end

            7'b0000011: begin // I-type load
                reg_write = 1;
                alu_src   = 1;
                alu_op    = 4'b0000; // ADDI for address calculation
                mem_read   = 1;
                result_src = 2'b01;  // rd = data from memory
                imm_type   = 3'd0;   // I
            end

            7'b0100011: begin // S-type store
                alu_src   = 1;
                alu_op    = 4'b0000; // address = rs1 + imm
                mem_write = 1;
                imm_type  = 3'd1;    // S
            end

            7'b1100011: begin // B-type branch
                alu_src  = 0;        // compare rs1 with rs2
                branch   = 1;
                imm_type = 3'd2;     // B
                case (funct3)
                    3'b000, 3'b001: alu_op = 4'b0001; // BEQ, BNE   -> SUB (equal if result is 0)
                    3'b100, 3'b101: alu_op = 4'b0011; // BLT, BGE   -> SLT
                    3'b110, 3'b111: alu_op = 4'b0100; // BLTU, BGEU -> SLTU
                    default:        alu_op = 4'b0001;
                endcase
            end

            7'b0110111: begin // U-type LUI
                reg_write  = 1;
                result_src = 2'b11;  // rd = immediate
                imm_type   = 3'd3;   // U
            end

            7'b0010111: begin // U-type AUIPC
                reg_write = 1;
                alu_a_src = 1;       // ALU a = PC
                alu_src   = 1;       // ALU b = immediate
                alu_op    = 4'b0000; // rd = PC + imm
                imm_type  = 3'd3;    // U
            end

            7'b1101111: begin // J-type JAL
                reg_write  = 1;
                jump       = 1;
                result_src = 2'b10;  // rd = PC + 4 (return address)
                imm_type   = 3'd4;   // J
            end

            7'b1100111: begin // I-type JALR
                reg_write  = 1;
                jalr       = 1;
                alu_src    = 1;
                alu_op     = 4'b0000; // target = rs1 + imm
                result_src = 2'b10;   // rd = PC + 4 (return address)
                imm_type   = 3'd0;    // I
            end

            7'b0001111: ; // FENCE  - no-op (single core, no caches)
            7'b1110011: ; // ECALL / EBREAK - no-op for now (no exceptions yet)

            default: ;
        endcase
    end

endmodule


module immgen (
    input  logic [31:0] instruction,
    input  logic [2:0]  imm_type,     // 0 = I, 1 = S, 2 = B, 3 = U, 4 = J
    output logic [31:0] imm
);

    always_comb begin
        case (imm_type)
            3'd0: imm = {{20{instruction[31]}}, instruction[31:20]};                                // I
            3'd1: imm = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};             // S
            3'd2: imm = {{19{instruction[31]}}, instruction[31], instruction[7],
                         instruction[30:25], instruction[11:8], 1'b0};                              // B
            3'd3: imm = {instruction[31:12], 12'b0};                                                // U
            3'd4: imm = {{11{instruction[31]}}, instruction[31], instruction[19:12],
                         instruction[20], instruction[30:21], 1'b0};                                // J
            default: imm = 32'd0;
        endcase
    end

endmodule
