`timescale 1ns / 1ps
module xcom_instruction_pipeline_tb;
    reg clk;
    reg rst_n;
    reg start;
    reg program_write_enable;
    reg [4:0] program_write_address;
    reg [15:0] program_write_data;
    reg [7:0] gpio_input;
    wire [7:0] gpio_output;
    wire busy;
    wire halted;
    wire [4:0] program_counter;
    integer errors;

    xcom_instruction_pipeline dut(
        .clk(clk),
        .rst_n(rst_n),
        .start(start),

        .program_write_enable(program_write_enable),
        .program_write_address(program_write_address),
        .program_write_data(program_write_data),

        .gpio_input(gpio_input),
        .gpio_output(gpio_output),

        .busy(busy),
        .halted(halted),
        .program_counter(program_counter)
    );

    always #5 clk = ~clk;

    task check;
        input condition;
        input [255:0] message;

        begin
            if (condition) begin
                $display("PASS: %0s", message);
            end
            else begin
                $display("FAIL: %0s", message);
                errors = errors + 1;
            end
        end
    endtask

    task program_instruction;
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

    always @(posedge clk) begin
        #1;

        $display(
            "TRACE PC=%02h INS=%04h OP=%h EXEC=%b HALT=%b | IMM=%02h RA=%02h RB=%02h ALU=%02h | REG_WE=%b WD=%h WDATA=%02h | RAM_WE=%b RAM_ADDR=%h RAM_WDATA=%02h RAM_RDATA=%02h | GPIO=%02h",
            dut.program_counter,
            dut.instruction_data,
            dut.opcode,
            dut.instruction_execute,
            dut.halt_enable,
            dut.immediate_value,
            dut.register_data_a,
            dut.register_data_b,
            dut.execution_result,
            dut.register_write_enable,
            dut.writeback_destination,
            dut.writeback_data,
            dut.data_write_enable,
            dut.data_address,
            dut.data_write_data,
            dut.data_read_data,
            gpio_output
        );
    end

    initial begin

        clk = 0;
        rst_n = 0;
        start = 0;

        program_write_enable = 0;
        program_write_address = 0;
        program_write_data = 0;

        gpio_input = 0;
        errors = 0;

        repeat (3) @(negedge clk);

        rst_n = 1;

        program_instruction(5'd0, 16'h122A); // LDI R1, 0x2A

        program_instruction(5'd1, 16'hD043); // STORE R1, [3]

        program_instruction(5'd2, 16'hE403); // LOAD R2, [3]

        program_instruction(5'd3, 16'h4080); // OUT R2

        program_instruction(5'd4, 16'hF000); // HALT

        @(negedge clk);
        start = 1;
        @(negedge clk);

        start = 0;
        repeat (12) @(negedge clk);

        $display("XCOM PIPELINE FINAL DEBUG");

        $display("GPIO OUTPUT      = 0x%02h", gpio_output);
        $display("GPIO INPUT       = 0x%02h", gpio_input);
        $display("PROGRAM COUNTER  = 0x%02h", program_counter);
        $display("BUSY             = %b", busy);
        $display("HALTED           = %b", halted);

        check(halted == 1,
              "Processor halted");

        check(busy == 0,
              "Processor no longer busy");

        check(gpio_output == 8'h2A,
              "LDI STORE LOAD OUT program produced expected GPIO");

        check(program_counter == 5'd4,
              "PC remains on HALT instruction");

        if (errors == 0)
            $display("ALL XCOM INSTRUCTION PIPELINE TESTS PASSED!");
        else
            $display("PIPELINE TEST FAILED: %0d errors", errors);

        $finish;
    end
endmodule
