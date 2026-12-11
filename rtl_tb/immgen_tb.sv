`timescale 1ns/1ps


module immgen_tb;

    logic [31:0] instruction;
    logic [31:0] immediate;
    logic [31:0] expected;
    logic [2:0]  imm_type;
    int          errors = 0;

    // Instantiate the Immediate Generator
    immgen my_immgen (
        .instruction(instruction),
        .imm_type(imm_type),
        .imm(immediate)
    );

    initial begin
        // Test cases for different instruction types
        // I-type: 0x80000093 (ADDI x1, x0, -2048)
        instruction = 32'h80000093; imm_type = 3'd0; expected = 32'hFFFFF800; #5;
        if (immediate !== expected) begin $display("Error [I-type]: instruction=%h, immediate=%h, expected=%h", instruction, immediate, expected); errors++; end

        // S-type: 0xFE30AE23 (SW x3, -4(x1))
        instruction = 32'hFE30AE23; imm_type = 3'd1; expected = 32'hFFFFFFFC; #5;
        if (immediate !== expected) begin $display("Error [S-type]: instruction=%h, immediate=%h, expected=%h", instruction, immediate, expected); errors++; end

        // B-type: 0xFEF506E3 (BEQ x10, x15, -20)
        instruction = 32'hFEF506E3; imm_type = 3'd2; expected = 32'hFFFFFFEC; #5;
        if (immediate !== expected) begin $display("Error [B-type]: instruction=%h, immediate=%h, expected=%h", instruction, immediate, expected); errors++; end

        // B-type: 0x00F500E3 (BEQ x10, x15, 2048) - bit 7 and bit 31 differ
        instruction = 32'h00F500E3; imm_type = 3'd2; expected = 32'h00000800; #5;
        if (immediate !== expected) begin $display("Error [B-type]: instruction=%h, immediate=%h, expected=%h", instruction, immediate, expected); errors++; end

        // U-type: 0x000022B7 (LUI x5, 0x2)
        instruction = 32'h000022B7; imm_type = 3'd3; expected = 32'h00002000; #5;
        if (immediate !== expected) begin $display("Error [U-type]: instruction=%h, immediate=%h, expected=%h", instruction, immediate, expected); errors++; end

        // J-type: 0x0040006F (JAL x0, 4)
        instruction = 32'h0040006F; imm_type = 3'd4; expected = 32'h00000004; #5;
        if (immediate !== expected) begin $display("Error [J-type]: instruction=%h, immediate=%h, expected=%h", instruction, immediate, expected); errors++; end

        // J-type: 0x0010006F (JAL x0, 2048) - bit 20 and bit 31 differ
        instruction = 32'h0010006F; imm_type = 3'd4; expected = 32'h00000800; #5;
        if (immediate !== expected) begin $display("Error [J-type]: instruction=%h, immediate=%h, expected=%h", instruction, immediate, expected); errors++; end

        // J-type: 0xFFDFF06F (JAL x0, -4)
        instruction = 32'hFFDFF06F; imm_type = 3'd4; expected = 32'hFFFFFFFC; #5;
        if (immediate !== expected) begin $display("Error [J-type]: instruction=%h, immediate=%h, expected=%h", instruction, immediate, expected); errors++; end

        $display("Immediate Generator Test Completed with %0d errors", errors);
    end

endmodule
    