// ALU Features for RV32I:
// 10 RV32I operations: ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND
// ADD, SUB, XOR, OR, AND
// SLL = Shift Left Logical
// SLT = Set Less Than (signed comparison)
// SLTU = Set Less Than Unsigned (unsigned comparison)
// SRL = Shift Right Logical
// SRA = Shift Right Arithmetic

module alu (
    input  logic [31:0] a, // input a
    input  logic [31:0] b, // input b
    input  logic [3:0] operation, // operation selector (funct3 + funct7)
    output logic [31:0] result // output
);


always_comb begin
    case (operation)
        4'b0000: result = a + b;
        4'b0001: result = a - b;
        4'b0010: result = a << b[4:0];
        4'b0011: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
        4'b0100: result = (a < b) ? 32'd1 : 32'd0;
        4'b0101: result = a ^ b;
        4'b0110: result = a >> b[4:0];
        4'b0111: result = $signed(a) >>> b[4:0];
        4'b1000: result = a | b;
        4'b1001: result = a & b;
        default: result = 32'd0;
    endcase
end

endmodule