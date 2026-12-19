`timescale 1ns / 1ps
module xcom_program_loader_tb;
    reg clk;
    reg rst_n;
    reg load_enable;
    reg [15:0] load_data;
    reg load_done;
    wire program_write_enable;
    wire [4:0] program_write_address;
    wire [15:0] program_write_data;
    wire program_ready;
    wire [5:0] words_loaded;

    integer errors;
    xcom_program_loader dut (
        .clk(clk),
        .rst_n(rst_n),
        .load_enable(load_enable),
        .load_data(load_data),
        .load_done(load_done),
        .program_write_enable(program_write_enable),
        .program_write_address(program_write_address),
        .program_write_data(program_write_data),
        .program_ready(program_ready),
        .words_loaded(words_loaded)
    );
    always #5 clk = ~clk;

    task load_word;
        input [15:0] data;
        input [4:0] expected_address;
        begin
            @(negedge clk);
            load_enable = 1'b1;
            load_data = data;

            @(posedge clk);
            #1;

            if (program_write_enable &&
                program_write_address == expected_address &&
                program_write_data == data) begin
                $display("PASS: Loaded %h at address %d",
                         data, expected_address);
            end
            else begin
                $display("FAIL: Incorrect write at address %d",
                         expected_address);
                errors = errors + 1;
            end
        end
    endtask
    initial begin
        clk = 0;
        rst_n = 0;
        load_enable = 0;
        load_data = 0;
        load_done = 0;
        errors = 0;
        $display("XCOM PROGRAM LOADER TEST");

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1;
        load_word(16'h122A, 5'd0);
        load_word(16'hD043, 5'd1);
        load_word(16'hE403, 5'd2);
        @(negedge clk);
        load_enable = 0;
        load_done = 1;

        @(posedge clk);
        #1;

        if (program_ready) begin
            $display("PASS: Program ready asserted");
        end
        else begin
            $display("FAIL: Program ready not asserted");
            errors = errors + 1;
        end

        if (words_loaded == 6'd3) begin
            $display("PASS: Correct word count");
        end
        else begin
            $display("FAIL: Word count = %d", words_loaded);
            errors = errors + 1;
        end

        @(negedge clk);
        load_done = 0;

        if (errors == 0)
            $display("ALL PROGRAM LOADER TESTS PASSED!");
        else
            $display("PROGRAM LOADER TESTS FAILED: %0d errors", errors);
        $finish;
    end
endmodule
