`timescale 1ns / 1ps
module xcom_instruction_writeback_stage(
    input wire decoded_register_write_enable,
    input wire memory_read_enable,

    input wire [2:0] destination_register_in,

    input wire [7:0] alu_result,
    input wire [7:0] memory_read_data,

    output wire register_write_enable,
    output wire [2:0] destination_register_out,

    output wire external_data_enable,
    output wire [7:0] writeback_data
);

    assign register_write_enable =
        decoded_register_write_enable || memory_read_enable;

    assign destination_register_out = destination_register_in;

    assign external_data_enable = memory_read_enable;

    assign writeback_data =
        memory_read_enable ? memory_read_data : alu_result;

endmodule
