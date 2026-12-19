`timescale 1ns / 1ps
module xcom_loader_pipeline_top_tb;
    reg clk;
    reg rst_n;
    reg load_enable;
    reg [15:0] load_data;
    reg load_done;
    reg start;
    reg [7:0] gpio_input;
    wire [7:0] gpio_output;
    wire busy;
    wire halted;
    wire [4:0] program_counter;
    wire program_ready;
    wire [5:0] words_loaded;
    integer errors;

    xcom_loader_pipeline_top dut (
        .clk(clk),
        .rst_n(rst_n),

        .load_enable(load_enable),
        .load_data(load_data),
        .load_done(load_done),

        .start(start),

        .gpio_input(gpio_input),
        .gpio_output(gpio_output),

        .busy(busy),
        .halted(halted),
        .program_counter(program_counter),

        .program_ready(program_ready),
        .words_loaded(words_loaded)
    );

    always #5 clk = ~clk;
    task load_instruction;
        input [15:0] instruction;
        begin
            @(negedge clk);
            load_enable = 1'b1;
            load_data = instruction;

            @(negedge clk);
            load_enable = 1'b0;
        end
    endtask
    initial begin
        clk = 0;
        rst_n = 0;
        load_enable = 0;
        load_data = 0;
        load_done = 0;
        start = 0;
        gpio_input = 8'h00;
        errors = 0;
        $display("XCOM LOADER + PIPELINE SYSTEM TEST");

        repeat (3) @(negedge clk);
        rst_n = 1;

        $display("");
        $display("LOADING XCOM PROGRAM");

        load_instruction(16'h122A);
        load_instruction(16'hD043);
        load_instruction(16'hE403);
        load_instruction(16'h4080); 
        load_instruction(16'hF000);
        @(negedge clk);
        load_enable = 0;
        load_done = 1;
        repeat (3) @(negedge clk);
        load_done = 0;
        if (program_ready && words_loaded == 6'd5) begin
            $display("PASS: Program loaded successfully");
        end
        else begin
            $display("FAIL: Loader status incorrect");
            errors = errors + 1;
        end
        $display("STARTING XCOM CPU");

        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        repeat (20) @(negedge clk);

        $display("");
        $display("SYSTEM RESULTS");
        $display("GPIO OUTPUT = %h", gpio_output);
        $display("BUSY = %b", busy);
        $display("HALTED = %b", halted);
        $display("PROGRAM COUNTER = %h", program_counter);
        $display("WORDS LOADED = %d", words_loaded);

        if (halted) begin
            $display("PASS: CPU halted");
        end
        else begin
            $display("FAIL: CPU did not halt");
            errors = errors + 1;
        end

        if (!busy) begin
            $display("PASS: CPU no longer busy");
        end
        else begin
            $display("FAIL: CPU still busy");
            errors = errors + 1;
        end

        if (gpio_output == 8'h2A) begin
            $display("PASS: Program produced expected GPIO");
        end
        else begin
            $display("FAIL: GPIO output incorrect");
            errors = errors + 1;
        end

        if (program_counter == 5'd4) begin
            $display("PASS: PC remains on HALT instruction");
        end
        else begin
            $display("FAIL: PC incorrect");
            errors = errors + 1;
        end
        if (errors == 0)
            $display("ALL XCOM LOADER PIPELINE TESTS PASSED!");
        else
            $display("XCOM SYSTEM TEST FAILED: %0d errors", errors);

        $finish;
    end
endmodule
