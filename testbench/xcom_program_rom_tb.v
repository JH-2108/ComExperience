`timescale 1ns/1ps
module xcom_program_rom_tb;
    reg clk;
    reg write_enable;
    reg [4:0] write_address;
    reg [15:0] write_data;
    reg [4:0] read_address;
    wire [15:0] instruction;
    integer errors;

    xcom_program_rom uut (
        .clk(clk),

        .write_enable(write_enable),
        .write_address(write_address),
        .write_data(write_data),

        .read_address(read_address),
        .instruction(instruction)
    );

    always #5 clk = ~clk;

    task write_instruction;
        input [4:0] address;
        input [15:0] data;
        begin
            @(negedge clk);
            write_enable = 1'b1;
            write_address = address;
            write_data = data;

            @(negedge clk);
            write_enable = 1'b0;
        end
    endtask

    task check_instruction;
        input [4:0] address;
        input [15:0] expected;
        begin
            read_address = address;
            #1;

            if (instruction === expected) begin
                $display(
                    "PASS: Address %0d contains %h",
                    address,
                    instruction
                );
            end
            else begin
                $display(
                    "FAIL: Address %0d expected %h, got %h",
                    address,
                    expected,
                    instruction
                );
                errors = errors + 1;
            end
        end
    endtask
    initial begin
        clk = 0;

        write_enable = 0;
        write_address = 0;
        write_data = 0;
        read_address = 0;

        errors = 0;

        $display("XCOM PROGRAM MEMORY TEST");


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

        write_instruction(5'd1, 16'h20FF);
        check_instruction(5'd1, 16'h20FF);

        check_instruction(5'd0, 16'h10A5);
        check_instruction(5'd2, 16'hF000);
        check_instruction(5'd31, 16'hABCD);

        if (errors == 0) begin
            $display("ALL PROGRAM MEMORY TESTS PASSED");
        end
        else begin
            $display("PROGRAM MEMORY TEST FAILED: %0d errors", errors);
        end
        $finish;
    end
endmodule
