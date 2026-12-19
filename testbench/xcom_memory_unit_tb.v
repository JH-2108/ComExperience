`timescale 1ns / 1ps
module xcom_memory_unit_tb;
    reg clk;
    reg program_write_enable;
    reg [4:0] program_write_address;
    reg [15:0] program_write_data;
    reg [4:0] program_address;
    wire [15:0] instruction_data;
    reg data_write_enable;
    reg [4:0] data_address;
    reg [7:0] data_write_data;
    wire [7:0] data_read_data;
    integer errors;
    xcom_memory_unit uut (
        .clk(clk),

        .program_write_enable(program_write_enable),
        .program_write_address(program_write_address),
        .program_write_data(program_write_data),

        .program_address(program_address),
        .instruction_data(instruction_data),

        .data_write_enable(data_write_enable),
        .data_address(data_address),
        .data_write_data(data_write_data),
        .data_read_data(data_read_data)
    );

    always #5 clk = ~clk;

    task tick;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    task check;
        input condition;
        input [255:0] test_name;
        begin
            if (condition) begin
                $display("PASS: %0s", test_name);
            end
            else begin
                $display("FAIL: %0s", test_name);
                errors = errors + 1;
            end
        end
    endtask
    task program_word;
        input [4:0] address;
        input [15:0] data;
        begin
            program_write_enable = 1;
            program_write_address = address;
            program_write_data = data;
            tick();
            program_write_enable = 0;
            #1;
        end
    endtask

    task write_data_word;
        input [4:0] address;
        input [7:0] data;
        begin
            data_write_enable = 1;
            data_address = address;
            data_write_data = data;
            tick();
            data_write_enable = 0;
            #1;
        end
    endtask

    initial begin
        clk = 0;
        program_write_enable = 0;
        program_write_address = 0;
        program_write_data = 0;
        program_address = 0;

        data_write_enable = 0;
        data_address = 0;
        data_write_data = 0;

        errors = 0;

        $display("XCOM MEMORY UNIT TEST");

        program_word(5'd0, 16'h1234);
        program_address = 5'd0;
        #1;
        check(instruction_data == 16'h1234,
              "Program ROM write and fetch");

        program_word(5'd7, 16'hABCD);
        program_address = 5'd7;
        #1;
        check(instruction_data == 16'hABCD,
              "Program ROM address selection");

        program_address = 5'd0;
        #1;
        check(instruction_data == 16'h1234,
              "Program ROM address isolation");

        write_data_word(5'd3, 8'h5A);
        data_address = 5'd3;
        #1;
        check(data_read_data == 8'h5A,
              "Data RAM write and read");

        write_data_word(5'd12, 8'hC7);
        data_address = 5'd12;
        #1;
        check(data_read_data == 8'hC7,
              "Data RAM address selection");

        data_address = 5'd3;
        #1;
        check(data_read_data == 8'h5A,
              "Data RAM address isolation");

        program_address = 5'd7;
        data_address = 5'd12;
        #1;
        check(instruction_data == 16'hABCD &&
              data_read_data == 8'hC7,
              "Instruction and data memories operate independently");

        write_data_word(5'd3, 8'hE1);
        data_address = 5'd3;
        #1;
        check(data_read_data == 8'hE1,
              "Data RAM overwrite");

        program_word(5'd0, 16'h5678);
        program_address = 5'd0;
        #1;
        check(instruction_data == 16'h5678,
              "Program ROM overwrite");

        if (errors == 0)
            $display("ALL MEMORY UNIT TESTS PASSED!");
        else
            $display("MEMORY UNIT TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
