`timescale 1ns / 1ps
module xcom_engine_isa_tb;
    reg clk = 0;
    reg rst_n = 0;
    reg start = 0;
    reg prog_we = 0;
    reg [4:0] prog_addr = 0;
    reg [15:0] prog_data = 0;
    reg [7:0] gpio_in = 8'h08;
    wire [7:0] gpio_out;
    wire [7:0] gpio_oe;
    wire busy;
    wire halted;
    wire [4:0] pc;
    integer cycles = 0;

    xcom_engine dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .prog_we(prog_we),
        .prog_addr(prog_addr),
        .prog_data(prog_data),
        .gpio_in(gpio_in),
        .gpio_out(gpio_out),
        .gpio_oe(gpio_oe),
        .busy(busy),
        .halted(halted),
        .pc(pc)
    );

    always #10 clk = ~clk;

    always @(posedge clk)
        cycles <= cycles + 1;

    task load_instruction;
        input [4:0] address;
        input [15:0] instruction;
        begin
            @(negedge clk);
            prog_we = 1;
            prog_addr = address;
            prog_data = instruction;

            @(negedge clk);
            prog_we = 0;
        end
    endtask

    initial begin
        $dumpfile("compiled/xcom_engine_isa.vcd");
        $dumpvars(0, xcom_engine_isa_tb);

        #40;
        rst_n = 1;

        load_instruction(0, 16'h1081);

        load_instruction(1, 16'h1203);

        load_instruction(2, 16'hE008);

        load_instruction(3, 16'hD000);

        load_instruction(4, 16'hD040);

        load_instruction(5, 16'hD088);

        load_instruction(6, 16'hE242);

        load_instruction(7, 16'h4000);

        load_instruction(8, 16'hE483);

        load_instruction(9, 16'h4400);

        load_instruction(10, 16'h512C);

        load_instruction(11, 16'hF000);

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        wait (gpio_oe[2] == 1'b1);

        if (gpio_out[2] != 1'b1) begin
            $display("FAIL: OUTBIT did not set GPIO bit 2");
            $fatal;
        end

        $display("PASS: OUTBIT set GPIO bit 2");

        wait (gpio_out == 8'h80);

        if (gpio_oe != 8'hFF) begin
            $display("FAIL: GPIO output enable incorrect: %h", gpio_oe);
            $fatal;
        end

        $display("PASS: GPIO OUT produced 0x80");

        wait (halted == 1);

        if (gpio_out != 8'h01) begin
            $display("FAIL: Final GPIO output incorrect: %h", gpio_out);
            $fatal;
        end

        if (busy != 0) begin
            $display("FAIL: Engine still busy after HALT");
            $fatal;
        end

        if (cycles < 300) begin
            $display("FAIL: Extended WAIT did not execute");
            $fatal;
        end

        $display("XCOM ISA EXTENSION TEST PASSED");
        $display("AND verified");
        $display("SHL verified");
        $display("SHR verified");
        $display("SHRIN verified");
        $display("OUTBIT verified");
        $display("INBIT verified");
        $display("12-bit WAIT verified");
        $display("GPIO OUT = %h", gpio_out);
        $display("GPIO OE = %h", gpio_oe);

        $finish;
    end
    initial begin
        #1000000;
        $display("FAIL: Testbench timeout");
        $fatal;
    end

endmodule
