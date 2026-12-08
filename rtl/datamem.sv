module datamem (

    input  logic        clk,
    input  logic [31:0] addr,
    input  logic        write_enable,
    input  logic [31:0] write_data,
    output logic [31:0] read_data
);

    // 1KB - data starts empty
    logic [31:0] memory [0:255];

    // read
    assign read_data = memory[addr[9:2]];

    // write
    always_ff @(posedge clk) begin
        if (write_enable)
            memory[addr[9:2]] <= write_data;
    end




endmodule