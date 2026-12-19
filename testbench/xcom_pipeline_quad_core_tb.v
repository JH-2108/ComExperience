`timescale 1ns / 1ps
module xcom_pipeline_quad_core_tb;
    reg clk;
    reg rst_n;
    reg program_write_enable;
    reg [4:0] program_write_address;
    reg [15:0] program_write_data;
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
    integer errors;
    xcom_pipeline_quad_core dut (
        .clk(clk),
        .rst_n(rst_n),

        .program_write_enable(program_write_enable),
        .program_write_address(program_write_address),
        .program_write_data(program_write_data),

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
        .pc_3(pc_3)
    );
    always #5 clk = ~clk;

    task write_instruction;
        input [4:0] address;
        input [15:0] instruction;
        begin
            @(negedge clk);
            program_write_enable = 1;
            program_write_address = address;
            program_write_data = instruction;

            @(negedge clk);
            program_write_enable = 0;
        end
    endtask

    initial begin
        clk = 0;
        rst_n = 0;
        program_write_enable = 0;
        program_write_address = 0;
        program_write_data = 0;
        start = 0;
        gpio_input = 0;
        errors = 0;

        $display("XCOM PIPELINE QUAD CORE TEST");

        repeat (3) @(negedge clk);
        rst_n = 1;

        write_instruction(5'd0, 16'h122A); 
        write_instruction(5'd1, 16'hD043); 
        write_instruction(5'd2, 16'hE403); 
        write_instruction(5'd3, 16'h4080); 
        write_instruction(5'd4, 16'hF000); 

        $display("PASS: Program loaded into all cores");

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        repeat (20) @(negedge clk);

        $display("QUAD CORE RESULTS");
        $display("HALTED = %b", halted);
        $display("BUSY   = %b", busy);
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
            $display("FAIL: Not all cores halted");
            errors = errors + 1;
        end

        if (busy == 4'b0000) begin
            $display("PASS: All cores idle");
        end
        else begin
            $display("FAIL: One or more cores still busy");
            errors = errors + 1;
        end

        if (gpio_output_0 == 8'h2A &&
            gpio_output_1 == 8'h2A &&
            gpio_output_2 == 8'h2A &&
            gpio_output_3 == 8'h2A) begin
            $display("PASS: All cores produced expected GPIO");
        end
        else begin
            $display("FAIL: GPIO output mismatch");
            errors = errors + 1;
        end
        if (pc_0 == 5'd4 &&
            pc_1 == 5'd4 &&
            pc_2 == 5'd4 &&
            pc_3 == 5'd4) begin
            $display("PASS: All PCs remain on HALT instruction");
        end
        else begin
            $display("FAIL: Program counter mismatch");
            errors = errors + 1;
        end
        $display("");
        if (errors == 0)
            $display("ALL XCOM QUAD CORE TESTS PASSED!");
        else
            $display("QUAD CORE TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
