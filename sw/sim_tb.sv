// Runs whatever is in program.mem on cpu_top and reports I/O.
//   store to 0x80000000 -> prints "OUT: <value>"
//   store to 0x80000004 -> prints exit code and stops
`timescale 1ns/1ps
module sim_tb;
    logic clk = 0, rst_n = 0;
    logic [31:0] pc, instruction;

    cpu_top dut (.clk(clk), .rst_n(rst_n), .pc(pc), .instruction(instruction));

    always #5 clk = ~clk;

    int cycles = 0;
    always @(posedge clk) if (rst_n) begin
        cycles++;
        if (dut.mem_write && dut.alu_result == 32'h8000_0000)
            $display("OUT: %0d  (0x%h)", $signed(dut.rs2_data), dut.rs2_data);
        if (dut.mem_write && dut.alu_result == 32'h8000_0004) begin
            $display("EXIT: %0d after %0d cycles", dut.rs2_data, cycles);
            $finish;
        end
        if (cycles == 100000) begin
            $display("TIMEOUT after %0d cycles, PC = 0x%h", cycles, pc);
            for (int r = 1; r < 32; r++)
                $display("  x%0d = %0d (0x%h)", r, $signed(dut.my_regfile.registers[r]), dut.my_regfile.registers[r]);
            $finish;
        end
    end

    initial begin
        #12 rst_n = 1;
    end
endmodule
