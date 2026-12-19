`timescale 1ns / 1ps
module xcom_instruction_memory_stage_tb;
    reg memory_read_enable;
    reg memory_write_enable;
    reg [4:0] memory_address;
    reg [7:0] register_data;
    reg [7:0] memory_read_data;
    wire data_write_enable;
    wire [4:0] data_address;
    wire [7:0] data_write_data;
    wire external_data_enable;
    wire [7:0] external_data;
    integer errors;
    xcom_instruction_memory_stage dut(
        .memory_read_enable(memory_read_enable),
        .memory_write_enable(memory_write_enable),

        .memory_address(memory_address),
        .register_data(register_data),
        .memory_read_data(memory_read_data),

        .data_write_enable(data_write_enable),
        .data_address(data_address),
        .data_write_data(data_write_data),

        .external_data_enable(external_data_enable),
        .external_data(external_data)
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
        memory_read_enable = 0;
        memory_write_enable = 0;
        memory_address = 0;
        register_data = 0;
        memory_read_data = 0;

        #10;

        check(data_write_enable == 0,
              "Write disabled initially");

        check(external_data_enable == 0,
              "Read data disabled initially");

        memory_write_enable = 1;
        memory_address = 5'd12;
        register_data = 8'hA5;

        #10;

        check(data_write_enable == 1,
              "STORE write enable");

        check(data_address == 5'd12,
              "STORE address");

        check(data_write_data == 8'hA5,
              "STORE write data");

        memory_write_enable = 0;
        memory_read_enable = 1;
        memory_address = 5'd7;
        memory_read_data = 8'h3C;

        #10;

        check(data_write_enable == 0,
              "LOAD does not write RAM");

        check(data_address == 5'd7,
              "LOAD address");

        check(external_data_enable == 1,
              "LOAD enables external data");

        check(external_data == 8'h3C,
              "LOAD returns RAM data");

        memory_read_enable = 0;
        memory_write_enable = 0;

        #10;

        check(data_write_enable == 0,
              "Idle write disabled");

        check(external_data_enable == 0,
              "Idle external data disabled");

        if (errors == 0)
            $display("ALL INSTRUCTION MEMORY STAGE TESTS PASSED!");
        else
            $display("TEST FAILED: %0d errors", errors);

        $finish;
    end
endmodule
