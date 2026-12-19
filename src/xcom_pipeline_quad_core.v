`timescale 1ns / 1ps
module xcom_pipeline_quad_core (
    input wire clk,
    input wire rst_n,
    input wire program_write_enable,
    input wire [4:0] program_write_address,
    input wire [15:0] program_write_data,
    input wire start,
    input wire [7:0] gpio_input,
    output wire [7:0] gpio_output_0,
    output wire [7:0] gpio_output_1,
    output wire [7:0] gpio_output_2,
    output wire [7:0] gpio_output_3,
    output wire [3:0] busy,
    output wire [3:0] halted,
    output wire [4:0] pc_0,
    output wire [4:0] pc_1,
    output wire [4:0] pc_2,
    output wire [4:0] pc_3
);

    xcom_instruction_pipeline core_0 (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),

        .program_write_enable(program_write_enable),
        .program_write_address(program_write_address),
        .program_write_data(program_write_data),

        .gpio_input(gpio_input),
        .gpio_output(gpio_output_0),

        .busy(busy[0]),
        .halted(halted[0]),
        .program_counter(pc_0)
    );

    xcom_instruction_pipeline core_1 (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),

        .program_write_enable(program_write_enable),
        .program_write_address(program_write_address),
        .program_write_data(program_write_data),

        .gpio_input(gpio_input),
        .gpio_output(gpio_output_1),

        .busy(busy[1]),
        .halted(halted[1]),
        .program_counter(pc_1)
    );

    xcom_instruction_pipeline core_2 (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),

        .program_write_enable(program_write_enable),
        .program_write_address(program_write_address),
        .program_write_data(program_write_data),

        .gpio_input(gpio_input),
        .gpio_output(gpio_output_2),

        .busy(busy[2]),
        .halted(halted[2]),
        .program_counter(pc_2)
    );

    xcom_instruction_pipeline core_3 (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),

        .program_write_enable(program_write_enable),
        .program_write_address(program_write_address),
        .program_write_data(program_write_data),

        .gpio_input(gpio_input),
        .gpio_output(gpio_output_3),

        .busy(busy[3]),
        .halted(halted[3]),
        .program_counter(pc_3)
    );
endmodule
