`timescale 1ns / 1ps

module xcom_memory_unit(
    input wire clk,

    input wire program_write_enable,
    input wire [4:0] program_write_address,
    input wire [15:0] program_write_data,

    input wire [4:0] program_address,
    output wire [15:0] instruction_data,

    input wire data_write_enable,
    input wire [4:0] data_address,
    input wire [7:0] data_write_data,
    output wire [7:0] data_read_data
);
    xcom_program_rom program_memory(
        .clk(clk),
        .write_enable(program_write_enable),
        .write_address(program_write_address),
        .write_data(program_write_data),
        .read_address(program_address),
        .instruction(instruction_data)
    );

    xcom_data_ram data_memory (
        .clk(clk),
        .write_enable(data_write_enable),
        .write_address(data_address),
        .read_address(data_address),
        .write_data(data_write_data),
        .read_data(data_read_data)
    );
endmodule