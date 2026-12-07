module regfile (

    input       clk,

    input       [4:0] read_from_addr1,
    input       [4:0] read_from_addr2,

    input       [4:0] write_to_addr,
    input       write_enable,
    input       [31:0] write_data,

    output      [31:0] data_from_addr1 , // reads data from read_from_addr1
    output      [31:0] data_from_addr2  // reads data from read_from_addr2
);
// possible things to do with register
// read from register:
// can read one or two registers based on the read addresses
// write to register (if write is enabled, write from write_data)


// reg file consists of 32x32-bit registers
logic [31:0] registers [31:0];

// WRITE
// if write is enabled then write to the address
// update: included handling for x0
always_ff @(posedge clk) begin
    if (write_enable)
        if (write_to_addr != 0)
           registers[write_to_addr] <= write_data;
end


// READ
// read from registers
// can be combinational
// reading x0 should always return 0
assign data_from_addr1 = (read_from_addr1 == 0) ? 32'd0 :
                         registers[read_from_addr1];
assign data_from_addr2 = (read_from_addr2 == 0) ? 32'd0 :
                         registers[read_from_addr2];


endmodule