module tt_um_jh_2108_xcom (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       ena,
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe
);
    wire [31:0] gpio_in;
    wire [31:0] gpio_out;
    wire [31:0] gpio_oe;
    wire [3:0] busy;
    wire [3:0] halted;
    wire [19:0] pc;
    wire uart_framing_error;
    wire core_rst_n = rst_n & ena;

    assign gpio_in = {
        16'b0,
        uio_in,
        ui_in[7:1],
        1'b0
    };

    assign uo_out  = gpio_out[7:0];
    assign uio_out = gpio_out[15:8];
    assign uio_oe  = gpio_oe[15:8];

    xcom_uart_system xcom_system (
        .clk(clk),
        .rst_n(core_rst_n),
        .uart_rx(ui_in[0]),

        .gpio_in(gpio_in),
        .gpio_out(gpio_out),
        .gpio_oe(gpio_oe),

        .busy(busy),
        .halted(halted),
        .pc(pc),
        .uart_framing_error(uart_framing_error)
    );
endmodule
