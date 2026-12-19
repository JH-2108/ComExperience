`timescale 1ns / 1ps 
module xcom_quad_core (
    input wire clk,
    input wire rst_n,
    input wire [3:0] start,
    input wire prog_we,
    input wire [1:0] prog_engine,
    input wire [4:0] prog_addr,
    input wire [15:0] prog_data,
    input wire [31:0] gpio_in,
    output wire [31:0] gpio_out,
    output wire [31:0] gpio_oe,
    output wire [3:0] busy,
    output wire [3:0] halted,
    output wire [19:0] pc
);
    genvar i;

    generate 
        for (i = 0; i < 4; i = i + 1) begin : ENGINE

            wire engine_prog_we;

            assign engine_prog_we = prog_we && (prog_engine == i); 
            xcom_engine engine_inst(
                .clk(clk),
                .rst_n(rst_n),
                .start(start[i]),
                .prog_we(engine_prog_we),
                .prog_addr(prog_addr),
                .prog_data(prog_data),
                .gpio_in(gpio_in[i*8 +: 8]),
                .gpio_out(gpio_out[i*8 +: 8]),
                .gpio_oe(gpio_oe[i*8 +: 8]),
                .busy(busy[i]),
                .halted(halted[i]),
                .pc(pc[i*5 +: 5])
            );

        end
    endgenerate
endmodule