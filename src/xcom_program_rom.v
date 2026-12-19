module xcom_program_rom (
    input wire clk,

        input wire [4:0] read_address,
    output wire [15:0] instruction,

    input wire write_enable,
    input wire [4:0] write_address,
    input wire [15:0] write_data
);

    reg [15:0] program_mem [0:31];

    assign instruction = program_mem[read_address];

    always @(posedge clk) begin
        if (write_enable) begin
            program_mem[write_address] <= write_data;
        end
    end
endmodule