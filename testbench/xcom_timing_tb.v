`timescale 1ns / 1ps
module xcom_timing_tb;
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
    integer rising_edges;
    integer falling_edges;
    integer cycle_count;

    xcom_engine dut(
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
            prog_we = 1'b1;
            prog_addr = address;
            prog_data = data;

            @(posedge clk);

            @(negedge clk);
            prog_we = 1'b0;
        end
    endtask

    initial begin
        $dumpfile("xcom_timing.vcd");
        $dumpvars(0, xcom_timing_tb);
        clk = 0;
        rst_n = 0; 
        start = 0; 
        prog_we = 0; 
        prog_addr = 0; 
        prog_data = 0; 
        gpio_in = 0; 
        rising_edges = 0;
        falling_edges = 0;
        cycle_count = 0;

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1;

        load_instruction(5'd0, 16'h8000);
        load_instruction(5'd1, 16'h5005);
        load_instruction(5'd2, 16'h9000);
        load_instruction(5'd3, 16'h5005);
        load_instruction(5'd4, 16'h6000);
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;

        repeat(200) begin
            @(posedge clk);
            cycle_count = cycle_count + 1;

            if (gpio_out[0] === 1'b1)
                rising_edges = rising_edges + 1;
            if (gpio_out[0] === 1'b0)
                falling_edges = falling_edges + 1;
        end

        $display("Cycles observed: %0d", cycle_count);
        $display("GPIO high sampels: %0d", rising_edges);
        $display("GPIO low samples: %0d", falling_edges);
        $display("Final PC: $0d", pc);

        if (rising_edges < 20 || falling_edges < 20) begin 
            $display("ERROR: GPIO did not toggle as it was expected to do so.");
            $fatal(1);
        end

        if (busy !== 1'b1) begin
            $display("ERROR: Engine should still be running");
            $fatal(1);
        end 

        $display("XCOM TIMING LOOP TEST PASSED!");

        $finish;
    end
endmodule