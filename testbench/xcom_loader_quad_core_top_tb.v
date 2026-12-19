`timescale 1ns / 1ps
module xcom_loader_quad_core_top_tb;
    reg clk;
    reg rst_n;

    reg load_enable;
    reg [15:0] load_data;
    reg load_done;
    reg start;

    reg [7:0] gpio_input;

    wire [7:0] gpio_output_0;
    wire [7:0] gpio_output_1;
    wire [7:0] gpio_output_2;
    wire [7:0] gpio_output_3;

    wire [3:0] busy;
    wire [3:0] halted;

    wire [4:0] pc_0;
    wire [4:0] pc_1;
    wire [4:0] pc_2;
    wire [4:0] pc_3;

    wire program_ready;
    wire [5:0] words_loaded;

    integer errors;

    xcom_loader_quad_core_top dut (
        .clk(clk),
        .rst_n(rst_n),

        .load_enable(load_enable),
        .load_data(load_data),
        .load_done(load_done),

        .start(start),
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
        .pc_3(pc_3),

        .program_ready(program_ready),
        .words_loaded(words_loaded)
    );
    always #5 clk = ~clk;

    task load_instruction;
        input [15:0] instruction;
        begin
            @(negedge clk);
            load_enable = 1;
            load_data = instruction;

            @(negedge clk);
            load_enable = 0;
        end
    endtask
    initial begin
        clk = 0;
        rst_n = 0;

        load_enable = 0;
        load_data = 0;
        load_done = 0;
        start = 0;

        gpio_input = 0;
        errors = 0;
        $display("XCOM LOADER QUAD CORE SYSTEM TEST");

        repeat (3) @(negedge clk);
        rst_n = 1;

        $display("LOADING PROGRAM");

        load_instruction(16'h122A); 
        load_instruction(16'hD043); 
        load_instruction(16'hE403); 
        load_instruction(16'h4080); 
        load_instruction(16'hF000); 

        @(negedge clk);
        load_done = 1;

        repeat (2) @(negedge clk);
        load_done = 0;

        if (program_ready && words_loaded == 6'd5) begin
            $display("PASS: Program loaded");
        end
        else begin
            $display("FAIL: Program loader status");
            errors = errors + 1;
        end

        $display("STARTING FOUR CORES");
        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        repeat (25) @(negedge clk);

        $display("SYSTEM RESULTS");
        $display("PROGRAM READY = %b", program_ready);
        $display("WORDS LOADED = %d", words_loaded);
        $display("HALTED = %b", halted);
        $display("BUSY = %b", busy);

        $display("CORE 0 GPIO = %h PC = %h",
                 gpio_output_0, pc_0);
        $display("CORE 1 GPIO = %h PC = %h",
                 gpio_output_1, pc_1);
        $display("CORE 2 GPIO = %h PC = %h",
                 gpio_output_2, pc_2);
        $display("CORE 3 GPIO = %h PC = %h",
                 gpio_output_3, pc_3);

        if (halted == 4'b1111) begin
            $display("PASS: All four cores halted");
        end
        else begin
            $display("FAIL: Core halt status");
            errors = errors + 1;
        end

        if (busy == 4'b0000) begin
            $display("PASS: All four cores idle");
        end
        else begin
            $display("FAIL: Core busy status");
            errors = errors + 1;
        end

        if (gpio_output_0 == 8'h2A &&
            gpio_output_1 == 8'h2A &&
            gpio_output_2 == 8'h2A &&
            gpio_output_3 == 8'h2A) begin
            $display("PASS: All four GPIO outputs correct");
        end
        else begin
            $display("FAIL: GPIO outputs");
            errors = errors + 1;
        end

        if (pc_0 == 5'd4 &&
            pc_1 == 5'd4 &&
            pc_2 == 5'd4 &&
            pc_3 == 5'd4) begin
            $display("PASS: All program counters correct");
        end
        else begin
            $display("FAIL: Program counters");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("ALL XCOM LOADER QUAD CORE SYSTEM TESTS PASSED!");
        else
            $display("SYSTEM TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
