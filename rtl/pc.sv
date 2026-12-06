module pc (
    input logic clk,
    input logic reset,
    input logic [31:0] next_pc,
    output logic [31:0] current_pc
);

    // updates the current pc to be the next pc
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            current_pc <= 32'd0; // Reset PC to 0
        end else begin
            current_pc <= next_pc; // Update PC to next_pc
        end
    end

    // next pc is calculated outside (either by +4, branch, or jump)

endmodule