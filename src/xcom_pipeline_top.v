`timescale 1ns / 1ps
module xcom_pipeline_top (
    input wire clk,
    input wire rst_n,

    input wire start,

    input wire program_write_enable,
    input wire [4:0] program_write_address,
    input wire [15:0] program_write_data,

    input wire [7:0] gpio_input,
    output wire [7:0] gpio_output,

    output wire busy,
    output wire halted,
    output wire [4:0] program_counter
);
    xcom_instruction_pipeline xcom_cpu (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),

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
