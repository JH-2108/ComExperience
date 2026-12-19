`timescale 1ns / 1ps
module xcom_instruction_fetch_unit_tb;
    reg clk;
    reg [4:0] program_counter;
    reg program_write_enable;
    reg [4:0] program_write_address;
    reg [15:0] program_write_data;
    wire [15:0] instruction_data;
    wire [4:0] instruction_address;
    integer errors;

    xcom_instruction_fetch_unit dut(
        .clk(clk),
        .program_counter(program_counter),

        .program_write_enable(program_write_enable),
        .program_write_address(program_write_address),
        .program_write_data(program_write_data),

        .instruction_data(instruction_data),
        .instruction_address(instruction_address)
    );

    always #5 clk = ~clk;

    task write_instruction;
        input [4:0] address;
        input [15:0] data;
        begin
            @(negedge clk);
            program_write_enable = 1'b1;
            program_write_address = address;
            program_write_data = data;

            @(negedge clk);
            program_write_enable = 1'b0;
        end
    endtask

    task check_instruction;
        input [4:0] address;
        input [15:0] expected;
        begin
            program_counter = address;
            #1;

            if (instruction_address !== address) begin
                $display("FAIL: Instruction address mismatch at %0d", address);
                errors = errors + 1;
            end
            else if (instruction_data !== expected) begin
                $display("FAIL: Instruction data mismatch at address %0d", address);
                $display("Expected: %h, Got: %h", expected, instruction_data);
                errors = errors + 1;
            end
            else begin
                $display("PASS: Instruction fetch at address %0d", address);
            end
        end
    endtask
    initial begin
        clk = 0;
        program_counter = 0;

        program_write_enable = 0;
        program_write_address = 0;
        program_write_data = 0;

        errors = 0;

        $display("XCOM INSTRUCTION FETCH UNIT TEST");

        write_instruction(5'd0, 16'h10A5);
        write_instruction(5'd1, 16'h4000);
        write_instruction(5'd2, 16'hF000);
        write_instruction(5'd7, 16'h1234);
        write_instruction(5'd31, 16'hABCD);

        check_instruction(5'd0, 16'h10A5);
        check_instruction(5'd1, 16'h4000);
        check_instruction(5'd2, 16'hF000);

        check_instruction(5'd7, 16'h1234);

        check_instruction(5'd31, 16'hABCD);

        check_instruction(5'd3, 16'hxxxx);
        check_instruction(5'd0, 16'h10A5);

        if (errors == 0) begin
            $display("");
            $display("ALL INSTRUCTION FETCH UNIT TESTS PASSED!");
        end
        else begin
            $display("");
            $display("INSTRUCTION FETCH UNIT TEST FAILED: %0d errors", errors);
        end

        $finish;
    end
endmodule
