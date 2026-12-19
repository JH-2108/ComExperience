`timescale 1ns / 1ps
module xcom_instruction_fetch_unit(
    input wire clk,
    input wire [4:0] program_counter,
    input wire program_write_enable,
    input wire [4:0] program_write_address,
    input wire [15:0] program_write_data,
    output wire [15:0] instruction_data,
    output wire [4:0] instruction_address
);
    assign instruction_address = program_counter;

    xcom_memory_unit memory_unit(
        .clk(clk),

        // Program memory write interface
        .program_write_enable(program_write_enable),
        .program_write_address(program_write_address),
        .program_write_data(program_write_data),

        .program_address(program_counter),
        .instruction_data(instruction_data),

        .data_write_enable(1'b0),
        .data_address(5'b00000),
        .data_write_data(8'b00000000),
        .data_read_data()
    );
endmodule
