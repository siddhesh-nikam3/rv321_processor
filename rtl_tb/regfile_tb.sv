`timescale 1ns/1ps

module regfile_tb;

    logic clk;
    logic [4:0] read_from_addr1, read_from_addr2, write_to_addr;
    logic [31:0] write_data;
    logic write_enable;
    logic [31:0] data_from_addr1, data_from_addr2;
    

    logic [31:0] expected_registers [31:0];
    int errors = 0;

    // Instantiate the regfile
    regfile my_regfile (
        .clk(clk),
        .read_from_addr1(read_from_addr1),
        .read_from_addr2(read_from_addr2),
        .write_to_addr(write_to_addr),
        .write_enable(write_enable),
        .write_data(write_data),
        .data_from_addr1(data_from_addr1),
        .data_from_addr2(data_from_addr2)
    );


    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10ns clock period
    end

    initial begin

        // test writing
        write_enable = 1;
        for (int i = 1; i < 32; i++) begin
            write_to_addr = i;
            write_data = $urandom();
            expected_registers[i] = write_data;
            #10; // wait for a clock cycle
        end
        write_enable = 0;
        // try modifying everything with write disabled
        for (int i = 1; i < 32; i++) begin
            write_to_addr = i;
            write_data = $urandom();
            #10; // wait for a clock cycle
        end

        

        // test reading
        for (int i = 1; i < 32; i++) begin
            read_from_addr1 = i;
            read_from_addr2 = 32 - i;
            #10; // wait for a clock cycle
            $display("Read from addr1: %0d, data: %0d", read_from_addr1, data_from_addr1);
            $display("Read from addr2: %0d, data: %0d", read_from_addr2, data_from_addr2);

            if (data_from_addr1 !== expected_registers[read_from_addr1]) begin
                $display("Error: Read data from addr1 does not match written data");
                errors++;
            end
            if (data_from_addr2 !== expected_registers[read_from_addr2]) begin
                $display("Error: Read data from addr2 does not match written data");
                errors++;
            end

        end


        // test writing to x0
        write_enable = 1;
        write_to_addr = 0;
        write_data = $urandom();
        #10; // wait for a clock cycle
        expected_registers[0] = 32'd0;
        write_enable = 0;

        // test reading from x0
        read_from_addr1 = 0;
        read_from_addr2 = 0;
        #10; // wait for a clock cycle
        $display("Read from addr1: %0d, data: %0d", read_from_addr1, data_from_addr1);
        $display("Read from addr2: %0d, data: %0d", read_from_addr2, data_from_addr2);

        if (data_from_addr1 !== expected_registers[read_from_addr1]) begin
            $display("Error: Read data from addr1 does not match written data");
            errors++;
        end
        if (data_from_addr2 !== expected_registers[read_from_addr2]) begin
            $display("Error: Read data from addr2 does not match written data");
            errors++;
        end


        $display("Test completed with %0d errors", errors);
        
        $finish;

    end
    

endmodule