`timescale 1ns / 1ps
module xcom_instruction_memory_stage(
    input wire memory_read_enable,
    input wire memory_write_enable,

    input wire [4:0] memory_address,
    input wire [7:0] register_data,

    input wire [7:0] memory_read_data,

    output wire data_write_enable,
    output wire [4:0] data_address,
    output wire [7:0] data_write_data,

    output wire external_data_enable,
    output wire [7:0] external_data
);

    assign data_write_enable = memory_write_enable;
    assign data_address = memory_address;
    assign data_write_data = register_data;

    assign external_data_enable = memory_read_enable;
    assign external_data = memory_read_data;

endmodule
