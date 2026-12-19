`timescale 1ns/1ps
module xcom_data_ram (
    input wire clk,

    input wire write_enable,
    input wire [4:0] write_address,
    input wire [7:0] write_data,

    input wire [4:0] read_address,
    output wire [7:0] read_data
);

    reg [7:0] memory [0:31];

    always @(posedge clk) begin
        if (write_enable) begin
            memory[write_address] <= write_data;
        end
    end
    assign read_data = memory[read_address];

endmodule
