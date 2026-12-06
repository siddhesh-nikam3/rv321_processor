`timescale 1ns/1ps
// random numbers getting added

module alu_tb;

    logic [31:0] a, b;
    logic [3:0]  operation;
    logic [31:0] result;
    logic [31:0] expected;
    int          errors = 0;

    // Instantiate the ALU
    alu my_alu (.a(a), .b(b), .operation(operation), .result(result));

    initial begin
        // add
        for (int i = 0; i < 10; i++) begin
            a = $urandom(); b = $urandom(); operation = 4'b0000; // Add 2 Randoms
            #5 expected = a + b;

            if (result !== expected) 
                begin $display("Error [ADD]: a=%0d, b=%0d, result=%0d, expected=%0d", a, b, result, expected); errors++; end
        end

        // sub
        for (int i = 0; i < 10; i++) begin
            a = $urandom(); b = $urandom(); operation = 4'b0001; // Subtract 2 Randoms
            #5 expected = a - b;

            if (result !== expected)  
                begin $display("Error [SUB]: a=%0d, b=%0d, result=%0d, expected=%0d", a, b, result, expected); errors++; end
        end

        // logic shift left
        for (int i = 0; i < 10; i++) begin
            a = $urandom(); b = $urandom(); operation = 4'b0010; // Logic Shift Left
            #5 expected = a << b[4:0];

            if (result !== expected)  
                begin $display("Error [SLL]: a=%0d, b=%0d, result=%0d, expected=%0d", a, b, result, expected); errors++; end
        end

        // logic shift right
        for (int i = 0; i < 10; i++) begin
            a = $urandom(); b = $urandom(); operation = 4'b0110; // Logic Shift Right
            #5 expected = a >> b[4:0];

            if (result !== expected)  
                begin $display("Error [SRL]: a=%0d, b=%0d, result=%0d, expected=%0d", a, b, result, expected); errors++; end
        end

        // arithmetic shift right
        for (int i = 0; i < 10; i++) begin
            a = $urandom(); b = $urandom(); operation = 4'b0111; // Arithmetic Shift Right
            #5 expected = $signed(a) >>> b[4:0];

            if (result !== expected)  
                begin $display("Error [SRA]: a=%0d, b=%0d, result=%0d, expected=%0d", a, b, result, expected); errors++; end
        end

        // and
        for (int i = 0; i < 10; i++) begin
            a = $urandom(); b = $urandom(); operation = 4'b1001; // AND
            #5 expected = a & b;

            if (result !== expected)  
                begin $display("Error [AND]: a=%0d, b=%0d, result=%0d, expected=%0d", a, b, result, expected); errors++; end
        end

        // or
        for (int i = 0; i < 10; i++) begin
            a = $urandom(); b = $urandom(); operation = 4'b1000; // OR
            #5 expected = a | b;

            if (result !== expected)  
                begin $display("Error [OR]: a=%0d, b=%0d, result=%0d, expected=%0d", a, b, result, expected); errors++; end
        end

        // xor
        for (int i = 0; i < 10; i++) begin
            a = $urandom(); b = $urandom(); operation = 4'b0101; // XOR
            #5 expected = a ^ b;

            if (result !== expected)  
                begin $display("Error [XOR]: a=%0d, b=%0d, result=%0d, expected=%0d", a, b, result, expected); errors++; end
        end

        // set less than (signed)
        for (int i = 0; i < 10; i++) begin
            a = $urandom(); b = $urandom(); operation = 4'b0011; // Set Less Than (signed)
            #5 expected = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;

            if (result !== expected)  
                begin $display("Error [SLT]: a=%0d, b=%0d, result=%0d, expected=%0d", a, b, result, expected); errors++; end
        end

        // set less than (unsigned)
        for (int i = 0; i < 10; i++) begin
            a = $urandom(); b = $urandom(); operation = 4'b0100; // Set Less Than (unsigned)
            #5 expected = (a < b) ? 32'd1 : 32'd0;

            if (result !== expected)  
                begin $display("Error [SLTU]: a=%0d, b=%0d, result=%0d, expected=%0d", a, b, result, expected); errors++; end
        end

        // Display the test results 
        if (errors == 0) $display("All tests passed!");
        else             $display("%0d tests failed.", errors);

    $finish; // End simulation
    end

endmodule