// takes an instruction from each opcode group
// checks rd, rs1, rs2, funct3, funct7, and immediate fields
// and the control signals for each group

`timescale 1ns/1ps

module decode_tb;

    logic [31:0] instruction;
    logic [4:0]  rd, rs1, rs2;
    logic [2:0]  funct3;
    logic [6:0]  funct7;
    logic [31:0] immediate;
    logic        reg_write, alu_src, alu_a_src, mem_read, mem_write, branch, jump, jalr;
    logic [3:0]  alu_op;
    logic [1:0]  result_src;
    int          errors = 0;

    // Instantiate the Decoder
    decode my_decode (
        .instruction(instruction),
        .rd(rd),
        .rs1(rs1),
        .rs2(rs2),
        .funct3(funct3),
        .funct7(funct7),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .alu_op(alu_op),
        .alu_a_src(alu_a_src),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .branch(branch),
        .jump(jump),
        .jalr(jalr),
        .result_src(result_src),
        .imm(immediate)
    );

    initial begin
        // Test cases for different instruction types
        // R-type: 0x00A50533 (ADD x10, x10, x10)
        instruction = 32'h00A50533; #5;
        if (rd !== 5'd10 || rs1 !== 5'd10 || rs2 !== 5'd10 || funct3 !== 3'b000 || funct7 !== 7'b0000000) begin
            $display("Error [R-type]: instruction=%h, rd=%0d, rs1=%0d, rs2=%0d, funct3=%b, funct7=%b", instruction, rd, rs1, rs2, funct3, funct7); errors++; end
        if (reg_write !== 1 || alu_src !== 0 || alu_op !== 4'd0 || mem_write !== 0 || branch !== 0 || result_src !== 2'b00) begin
            $display("Error [R-type control]: reg_write=%b alu_src=%b alu_op=%0d mem_write=%b branch=%b result_src=%b", reg_write, alu_src, alu_op, mem_write, branch, result_src); errors++; end

        // R-type: 0x402081B3 (SUB x3, x1, x2)
        instruction = 32'h402081B3; #5;
        if (rd !== 5'd3 || rs1 !== 5'd1 || rs2 !== 5'd2 || funct7 !== 7'b0100000 || alu_op !== 4'd1) begin
            $display("Error [SUB]: rd=%0d, rs1=%0d, rs2=%0d, funct7=%b, alu_op=%0d", rd, rs1, rs2, funct7, alu_op); errors++; end

        // I-type: 0x80000093 (ADDI x1, x0, -2048)
        instruction = 32'h80000093; #5;
        if (rd !== 5'd1 || rs1 !== 5'd0 || funct3 !== 3'b000 || immediate !== 32'hFFFFF800) begin
            $display("Error [I-type]: instruction=%h, rd=%0d, rs1=%0d, funct3=%b, immediate=%h", instruction, rd, rs1, funct3, immediate); errors++; end
        if (reg_write !== 1 || alu_src !== 1 || alu_op !== 4'd0 || result_src !== 2'b00) begin
            $display("Error [I-type control]: reg_write=%b alu_src=%b alu_op=%0d result_src=%b", reg_write, alu_src, alu_op, result_src); errors++; end

        // I-type: 0xFFF38313 (ADDI x6, x7, -1) - bit 30 is set but it must stay ADD
        instruction = 32'hFFF38313; #5;
        if (rd !== 5'd6 || rs1 !== 5'd7 || immediate !== 32'hFFFFFFFF || alu_op !== 4'd0) begin
            $display("Error [ADDI negative]: rd=%0d, rs1=%0d, immediate=%h, alu_op=%0d", rd, rs1, immediate, alu_op); errors++; end

        // Load: 0x7FF0A183 (LW x3, 2047(x1))
        instruction = 32'h7FF0A183; #5;
        if (rd !== 5'd3 || rs1 !== 5'd1 || funct3 !== 3'b010 || immediate !== 32'h000007FF) begin
            $display("Error [Load]: rd=%0d, rs1=%0d, funct3=%b, immediate=%h", rd, rs1, funct3, immediate); errors++; end
        if (reg_write !== 1 || alu_src !== 1 || alu_op !== 4'd0 || mem_read !== 1 || mem_write !== 0 || result_src !== 2'b01) begin
            $display("Error [Load control]: reg_write=%b alu_src=%b alu_op=%0d mem_read=%b mem_write=%b result_src=%b", reg_write, alu_src, alu_op, mem_read, mem_write, result_src); errors++; end

        // S-type: 0xFE30AE23 (SW x3, -4(x1))
        instruction = 32'hFE30AE23; #5;
        if (rs1 !== 5'd1 || rs2 !== 5'd3 || funct3 !== 3'b010 || immediate !== 32'hFFFFFFFC) begin
            $display("Error [S-type]: instruction=%h, rs1=%0d, rs2=%0d, funct3=%b, immediate=%h", instruction, rs1, rs2, funct3, immediate); errors++; end
        if (reg_write !== 0 || alu_src !== 1 || alu_op !== 4'd0 || mem_write !== 1) begin
            $display("Error [S-type control]: reg_write=%b alu_src=%b alu_op=%0d mem_write=%b", reg_write, alu_src, alu_op, mem_write); errors++; end

        // B-type: 0xFEF506E3 (BEQ x10, x15, -20)
        instruction = 32'hFEF506E3; #5;
        if (rs1 !== 5'd10 || rs2 !== 5'd15 || funct3 !== 3'b000 || immediate !== 32'hFFFFFFEC) begin
            $display("Error [B-type]: instruction=%h, rs1=%0d, rs2=%0d, funct3=%b, immediate=%h", instruction, rs1, rs2, funct3, immediate); errors++; end
        if (reg_write !== 0 || alu_src !== 0 || alu_op !== 4'd1 || branch !== 1 || jump !== 0) begin
            $display("Error [B-type control]: reg_write=%b alu_src=%b alu_op=%0d branch=%b jump=%b", reg_write, alu_src, alu_op, branch, jump); errors++; end

        // U-type: 0x000022B7 (LUI x5, 0x2)
        instruction = 32'h000022B7; #5;
        if (rd !== 5'd5 || immediate !== 32'h00002000) begin
            $display("Error [U-type]: instruction=%h, rd=%0d, immediate=%h", instruction, rd, immediate); errors++; end
        if (reg_write !== 1 || result_src !== 2'b11) begin
            $display("Error [U-type control]: reg_write=%b result_src=%b", reg_write, result_src); errors++; end

        // AUIPC: 0x00001C97 (AUIPC x25, 1)
        instruction = 32'h00001C97; #5;
        if (rd !== 5'd25 || immediate !== 32'h00001000) begin
            $display("Error [AUIPC]: rd=%0d, immediate=%h", rd, immediate); errors++; end
        if (reg_write !== 1 || alu_a_src !== 1 || alu_src !== 1 || alu_op !== 4'd0 || result_src !== 2'b00) begin
            $display("Error [AUIPC control]: reg_write=%b alu_a_src=%b alu_src=%b alu_op=%0d result_src=%b", reg_write, alu_a_src, alu_src, alu_op, result_src); errors++; end

        // J-type: 0x0040006F (JAL x0, 4)
        instruction = 32'h0040006F; #5;
        if (rd !== 5'd0 || immediate !== 32'h00000004) begin
            $display("Error [J-type]: instruction=%h, rd=%0d, immediate=%h", instruction, rd, immediate); errors++; end
        if (reg_write !== 1 || jump !== 1 || branch !== 0 || result_src !== 2'b10) begin
            $display("Error [J-type control]: reg_write=%b jump=%b branch=%b result_src=%b", reg_write, jump, branch, result_src); errors++; end

        // JALR: 0x00CF0FE7 (JALR x31, 12(x30))
        instruction = 32'h00CF0FE7; #5;
        if (rd !== 5'd31 || rs1 !== 5'd30 || immediate !== 32'h0000000C) begin
            $display("Error [JALR]: rd=%0d, rs1=%0d, immediate=%h", rd, rs1, immediate); errors++; end
        if (reg_write !== 1 || jalr !== 1 || jump !== 0 || alu_src !== 1 || alu_op !== 4'd0 || result_src !== 2'b10) begin
            $display("Error [JALR control]: reg_write=%b jalr=%b jump=%b alu_src=%b alu_op=%0d result_src=%b", reg_write, jalr, jump, alu_src, alu_op, result_src); errors++; end

        $display("Decoder Test Completed with %0d errors", errors);
    end
endmodule