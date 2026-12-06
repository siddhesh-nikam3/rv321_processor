`timescale 1ns/1ps

module fetch_tb;

    logic clk;
    logic reset;
    logic [31:0] next_pc;
    logic [31:0] current_pc;
    logic [31:0] instruction;

    logic [31:0] expected_mem [0:255];
    initial $readmemh("program.mem", expected_mem);
    int errors = 0;




    // Instantiate the PC
    pc my_pc (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .current_pc(current_pc)
    );

    // Instantiate the Instruction Memory
    instructionmem my_instructionmem (
        .clk(clk),
        .addr(current_pc),
        .instruction(instruction)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10ns clock period
    end

    initial begin
        // Reset the PC
        reset = 1;
        #10;
        reset = 0;
        #1;

        // checking PC and instruction right after reset
        if (current_pc !== 32'd0 || instruction !== expected_mem[0]) begin
            $display("Error: after reset PC=%0d, instruction=%h", current_pc, instruction);
            errors++; end
        else
            $display("Fetched instruction at PC=%0d: %h", current_pc, instruction);

        // Test fetching instructions
        for (int i = 0; i < 10; i++) begin
            next_pc = current_pc + 4; // Increment PC by 4
            #10; // Wait for a clock cycle
            
            // checking if PC went up by 4
            if (current_pc !== (i + 1) * 4) begin
                $display("Error: PC=%0d, expected PC=%0d", current_pc, (i + 1) * 4);
                errors++; end

            // checking if instruction matches
            if (instruction !== expected_mem[current_pc[9:2]]) begin
                $display("Error: Fetched instruction does not match expected instruction at PC=%0d", current_pc);
                errors++; end
            else
                $display("Fetched instruction at PC=%0d: %h", current_pc, instruction);
            
        end

        // error summary
        $display("Test completed with %0d errors", errors);

        $finish;
    end

endmodule