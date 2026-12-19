`timescale 1ns / 1ps
module xcom_engine_tb;
    reg clk;
    reg rst_n;
    reg start;
    reg prog_we;
    reg [4:0] prog_addr;
    reg [15:0] prog_data;
    reg [7:0] gpio_in;
    wire [7:0] gpio_out;
    wire [7:0] gpio_oe;
    wire busy;
    wire halted;
    wire [4:0] pc;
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
    always #5 clk = ~clk;
    task load_instruction;
        input [4:0] address;
        input [15:0] data;
        begin
            @(negedge clk);
            prog_we   = 1'b1;
            prog_addr = address;
            prog_data = data;
            @(posedge clk);
            @(negedge clk);
            prog_we = 1'b0;
        end
    endtask
    initial begin

        $dumpfile("xcom_engine.vcd");
        $dumpvars(0, xcom_engine_tb);

        clk= 1'b0;
        rst_n= 1'b0;
        start = 1'b0;
        prog_we= 1'b0;
        prog_addr= 5'd0;
        prog_data= 16'd0;
        gpio_in = 8'd0;

        repeat (3) @(posedge clk);

        @(negedge clk);
        rst_n = 1'b1;

        load_instruction(5'd0, 16'h10A5);
        load_instruction(5'd1, 16'h4000);
        load_instruction(5'd2, 16'hF000);

        $display("Program loaded.");

        @(negedge clk);
        start = 1'b1;
        @(posedge clk);
        @(negedge clk);
        start = 1'b0;

        fork
            begin
                wait (halted == 1'b1);
                $display("Engine halted successfully.");
            end

            begin
                repeat (30) @(posedge clk);
                $display("ERROR: Timeout waiting for halt.");
                $fatal(1);
            end
        join_any

        disable fork;

        if (gpio_out !== 8'hA5) begin
            $display("ERROR: GPIO output = %h, expected A5", gpio_out);
            $fatal(1);
        end

        if (gpio_oe !== 8'hFF) begin
            $display("ERROR: GPIO OE = %h, expected FF", gpio_oe);
            $fatal(1);
        end

        if (busy !== 1'b0) begin
            $display("ERROR: Engine still busy.");
            $fatal(1);
        end

        $display("XCOM ENGINE TEST PASSED");
        $display("GPIO OUT= %h", gpio_out);
        $display("GPIO OE= %h", gpio_oe);
        $display("PC= %h", pc);

        $finish;

    end

endmodule
