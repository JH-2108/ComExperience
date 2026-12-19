`timescale 1ns / 1ps

module xcom_loader_quad_core_top (
    input wire clk,
    input wire rst_n,

    input wire load_enable,
    input wire [15:0] load_data,
    input wire load_done,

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
    output wire [4:0] pc_3,

    output wire program_ready,
    output wire [5:0] words_loaded
);

    wire program_write_enable;
    wire [4:0] program_write_address;
    wire [15:0] program_write_data;

    wire cpu_start;

    assign cpu_start = start && program_ready;

    xcom_program_loader program_loader (
        .clk(clk),
        .rst_n(rst_n),

        .load_enable(load_enable),
        .load_data(load_data),
        .load_done(load_done),

        .program_write_enable(program_write_enable),
        .program_write_address(program_write_address),
        .program_write_data(program_write_data),

        .program_ready(program_ready),
        .words_loaded(words_loaded)
    );

    xcom_pipeline_quad_core quad_core(
        .clk(clk),
        .rst_n(rst_n),

        .program_write_enable(program_write_enable),
        .program_write_address(program_write_address),
        .program_write_data(program_write_data),

        .start(cpu_start),
        .gpio_input(gpio_input),

        .gpio_output_0(gpio_output_0),
        .gpio_output_1(gpio_output_1),
        .gpio_output_2(gpio_output_2),
        .gpio_output_3(gpio_output_3),

        .busy(busy),
        .halted(halted),

        .pc_0(pc_0),
        .pc_1(pc_1),
        .pc_2(pc_2),
        .pc_3(pc_3)
    );

endmodule 