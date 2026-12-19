`timescale 1ns / 1ps
module xcom_uart_system (
    input wire clk,
    input wire rst_n,
    input wire uart_rx,
    input wire [31:0] gpio_in,
    output wire [31:0] gpio_out,
    output wire [31:0] gpio_oe,
    output wire [3:0] busy,
    output wire [3:0] halted,
    output wire [19:0] pc,
    output wire uart_framing_error
);

    wire [7:0] uart_data;
    wire uart_data_valid;
    wire uart_busy;

    wire prog_we;
    wire [1:0] prog_engine;
    wire [4:0] prog_addr;
    wire [15:0] prog_data;

    wire [3:0] engine_start;

    xcom_uart_receiver #(
        .CLKS_PER_BIT(868)
    ) uart_receiver (
        .clk(clk),
        .rst_n(rst_n),
        .uart_rx(uart_rx),
        .data_out(uart_data),
        .data_valid(uart_data_valid),
        .busy(uart_busy),
        .framing_error(uart_framing_error)
    );

    xcom_uart_programmer programmer (
        .clk(clk),
        .rst_n(rst_n),
        .uart_data(uart_data),
        .uart_data_valid(uart_data_valid),
        .prog_we(prog_we),
        .prog_engine(prog_engine),
        .prog_addr(prog_addr),
        .prog_data(prog_data),
        .engine_start(engine_start)
    );

    xcom_quad_core quad_core (
        .clk(clk),
        .rst_n(rst_n),
        .start(engine_start),
        .prog_we(prog_we),
        .prog_engine(prog_engine),
        .prog_addr(prog_addr),
        .prog_data(prog_data),
        .gpio_in(gpio_in),
        .gpio_out(gpio_out),
        .gpio_oe(gpio_oe),
        .busy(busy),
        .halted(halted),
        .pc(pc)
    );

endmodule
