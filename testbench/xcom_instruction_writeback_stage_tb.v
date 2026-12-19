`timescale 1ns / 1ps
module xcom_instruction_writeback_stage_tb;
    reg decoded_register_write_enable;
    reg memory_read_enable;
    reg [2:0] destination_register_in;
    reg [7:0] alu_result;
    reg [7:0] memory_read_data;
    wire register_write_enable;
    wire [2:0] destination_register_out;
    wire external_data_enable;
    wire [7:0] writeback_data;
    integer errors;

    xcom_instruction_writeback_stage dut(
        .decoded_register_write_enable(decoded_register_write_enable),
        .memory_read_enable(memory_read_enable),

        .destination_register_in(destination_register_in),

        .alu_result(alu_result),
        .memory_read_data(memory_read_data),

        .register_write_enable(register_write_enable),
        .destination_register_out(destination_register_out),

        .external_data_enable(external_data_enable),
        .writeback_data(writeback_data)
    );
    task check;
        input condition;
        input [255:0] message;
        begin
            if (condition) begin
                $display("PASS: %0s", message);
            end else begin
                $display("FAIL: %0s", message);
                errors = errors + 1;
            end
        end
    endtask
    initial begin
        errors = 0;

        decoded_register_write_enable = 0;
        memory_read_enable = 0;
        destination_register_in = 0;
        alu_result = 0;
        memory_read_data = 0;

        #10;

        check(register_write_enable == 0,
              "Write disabled for non-writing instruction");

        check(external_data_enable == 0,
              "ALU data selected initially");

        decoded_register_write_enable = 1;
        destination_register_in = 3'd3;
        alu_result = 8'hA5;
        memory_read_data = 8'h3C;
        #10;
        check(register_write_enable == 1,
              "ALU instruction enables register write");

        check(destination_register_out == 3'd3,
              "ALU destination register forwarded");

        check(external_data_enable == 0,
              "ALU result selected");

        check(writeback_data == 8'hA5,
              "ALU result forwarded to writeback");

        decoded_register_write_enable = 0;
        memory_read_enable = 1;
        destination_register_in = 3'd5;
        alu_result = 8'h77;
        memory_read_data = 8'hC9;

        #10;

        check(register_write_enable == 1,
              "LOAD automatically enables register write");

        check(destination_register_out == 3'd5,
              "LOAD destination register forwarded");

        check(external_data_enable == 1,
              "LOAD selects external RAM data");

        check(writeback_data == 8'hC9,
              "LOAD data selected for writeback");

        decoded_register_write_enable = 0;
        memory_read_enable = 0;

        #10;

        check(register_write_enable == 0,
              "Writeback disabled when no write is required");

        check(writeback_data == 8'h77,
              "ALU data selected when LOAD is disabled");

        if (errors == 0)
            $display("ALL INSTRUCTION WRITEBACK STAGE TESTS PASSED!");
        else
            $display("TEST FAILED: %0d errors", errors);

        $finish;
    end
endmodule
