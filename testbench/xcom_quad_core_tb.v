`timescale 1ns / 1ps
module xcom_quad_core_tb;
    reg clk = 0;
    reg rst_n = 0;
    reg [3:0] start = 0;
    reg prog_we = 0;
    reg [1:0] prog_engine = 0;
    reg [4:0] prog_addr = 0;
    reg [15:0] prog_data = 0;
    reg [31:0] gpio_in = 0;
    wire [31:0] gpio_out;
    wire [31:0] gpio_oe;
    wire [3:0] busy;
    wire [3:0] halted;
    wire [19:0] pc;
    xcom_quad_core dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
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
    always #5 clk = ~clk;
    task load_instruction;
        input [1:0] engine;
        input [4:0] address;
        input [15:0] data;
        begin
            @(negedge clk);
            prog_we = 1;
            prog_engine = engine;
            prog_addr = address;
            prog_data = data;

            @(posedge clk);

            @(negedge clk);
            prog_we = 0;
        end
    endtask
    initial begin
        $dumpfile("xcom_quad_core.vcd");
        $dumpvars(0, xcom_quad_core_tb);
        repeat (3) @(posedge clk);

        @(negedge clk);
        rst_n = 1;
        load_instruction(0, 0, 16'h1011);
        load_instruction(0, 1, 16'h4000);
        load_instruction(0, 2, 16'hF000);
        load_instruction(1, 0, 16'h1022);
        load_instruction(1, 1, 16'h4000);
        load_instruction(1, 2, 16'hF000);
        load_instruction(2, 0, 16'h1044);
        load_instruction(2, 1, 16'h4000);
        load_instruction(2, 2, 16'hF000);
        load_instruction(3, 0, 16'h1088);
        load_instruction(3, 1, 16'h4000);
        load_instruction(3, 2, 16'hF000);
        @(negedge clk);
        start = 4'b1111;
        @(negedge clk);
        start = 4'b0000;
        wait (halted == 4'b1111);

        #1;
        if (gpio_out !== 32'h88442211) begin
            $display("ERROR: GPIO output = %h", gpio_out);
            $fatal(1);
        end
        if (gpio_oe !== 32'hFFFFFFFF) begin
            $display("ERROR: GPIO OE = %h", gpio_oe);
            $fatal(1);
        end
        if (busy !== 4'b0000) begin
            $display("ERROR: Engines still busy.");
            $fatal(1);
        end
        $display("XCOM QUAD CORE TEST PASSED");
        $display("GPIO OUT = %h", gpio_out);
        $display("HALTED   = %b", halted);
        $finish;
    end
    initial begin
        #5000;
        $display("ERROR: Simulation timeout.");
        $fatal(1);
    end
endmodule
