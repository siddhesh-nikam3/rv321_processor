// Basys 3 top level for the rv32i processor.
module basys3_top (
    input  logic        clk,    // 100 MHz
    input  logic        btnC,   // reset
    input  logic [15:0] sw,
    output logic [15:0] led
);

    wire [31:0] alu_a, alu_b, alu_result;
    wire [3:0] alu_operation;

    assign alu_a = 10;
    assign alu_b = 5;

    assign alu_operation = 4'b0000; // ADD operation

    // adds 10 and 5
    alu my_alu (.a(alu_a), .b(alu_b), .operation(alu_operation), .result(alu_result));

    // Display the result on the LEDs
    assign led = alu_result[15:0];
    

endmodule
