`timescale 1ns / 1ps
module xcom_loader_pipeline_top (
    input wire clk,
    input wire rst_n,
    input wire load_enable,
    input wire [15:0] load_data,
    input wire load_done,
    input wire start,
    input wire [7:0] gpio_input,
    output wire [7:0] gpio_output,
    output wire busy,
    output wire halted,
    output wire [4:0] program_counter,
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

    xcom_instruction_pipeline xcom_cpu (
        .clk(clk),
        .rst_n(rst_n),
        .start(cpu_start),

        .program_write_enable(program_write_enable),
        .program_write_address(program_write_address),
        .program_write_data(program_write_data),

        .gpio_input(gpio_input),
        .gpio_output(gpio_output),

        .busy(busy),
        .halted(halted),
        .program_counter(program_counter)
    );
endmodule
