module datamem (

    input  logic        clk,
    input  logic [31:0] addr,
    input  logic        write_enable,
    input  logic [31:0] write_data,
    input  logic [2:0]  funct3,       // size: 000 = byte, 001 = half, 010 = word (+ 1xx = unsigned load)
    output logic [31:0] read_data
);

    // 1KB - starts with the program's globals/constants (data.mem from sw/Makefile)
    logic [31:0] memory [0:255];
    initial $readmemh("data.mem", memory);

    // read: pick the byte / half / word out of the stored word, then extend
    logic [31:0] word;
    logic [7:0]  byte_val;
    logic [15:0] half_val;

    assign word     = memory[addr[9:2]];
    assign byte_val = word[8*addr[1:0] +: 8];
    assign half_val = word[16*addr[1] +: 16];

    always_comb begin
        case (funct3)
            3'b000:  read_data = {{24{byte_val[7]}}, byte_val};   // LB  (sign-extend)
            3'b001:  read_data = {{16{half_val[15]}}, half_val};  // LH  (sign-extend)
            3'b100:  read_data = {24'b0, byte_val};               // LBU (zero-extend)
            3'b101:  read_data = {16'b0, half_val};               // LHU (zero-extend)
            default: read_data = word;                            // LW
        endcase
    end

    // write: only change the bytes being stored
    always_ff @(posedge clk) begin
        if (write_enable) begin
            case (funct3[1:0])
                2'b00:   memory[addr[9:2]][8*addr[1:0] +: 8] <= write_data[7:0];   // SB
                2'b01:   memory[addr[9:2]][16*addr[1] +: 16] <= write_data[15:0];  // SH
                default: memory[addr[9:2]]                   <= write_data;        // SW
            endcase
        end
    end




endmodule