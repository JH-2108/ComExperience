`timescale 1ns / 1ps
module xcom_execution_unit_tb;
    reg clk;
    reg rst_n;

    reg register_write_enable;
    reg [2:0] destination_register;
    reg [2:0] source_register_a;
    reg [2:0] source_register_b;
    reg [3:0] alu_opcode;

    reg immediate_enable;
    reg [7:0] immediate_value;
    reg external_data_enable;
    reg [7:0] external_data;
    wire [7:0] execution_result;

    wire carry_flag;
    wire zero_flag;
    wire negative_flag;
    wire overflow_flag;

    wire [7:0] register_data_a;
    wire [7:0] register_data_b;

    integer errors;

    xcom_execution_unit uut (
        .clk(clk),
        .rst_n(rst_n),

        .register_write_enable(register_write_enable),
        .destination_register(destination_register),

        .source_register_a(source_register_a),
        .source_register_b(source_register_b),

        .alu_opcode(alu_opcode),

        .immediate_enable(immediate_enable),
        .immediate_value(immediate_value),

        .external_data_enable(external_data_enable),
        .external_data(external_data),

        .execution_result(execution_result),

        .carry_flag(carry_flag),
        .zero_flag(zero_flag),
        .negative_flag(negative_flag),
        .overflow_flag(overflow_flag),

        .register_data_a(register_data_a),
        .register_data_b(register_data_b)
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

    task write_register;
        input [2:0] reg_addr;
        input [7:0] reg_data;
        begin
            source_register_a = 3'd0;
            source_register_b = 3'd0;
            destination_register = reg_addr;
            immediate_enable = 1'b1;
            immediate_value = reg_data;
            alu_opcode = 4'h0;
            external_data_enable = 1'b0;
            register_write_enable = 1'b1;
            tick();
            register_write_enable = 1'b0;
            #1;
        end
    endtask
    initial begin
        clk = 0;
        rst_n = 0;

        register_write_enable = 0;
        destination_register = 0;

        source_register_a = 0;
        source_register_b = 0;

        alu_opcode = 0;

        immediate_enable = 0;
        immediate_value = 0;

        external_data_enable = 0;
        external_data = 0;

        errors = 0;
        $display("XCOM EXECUTION UNIT TEST");
        tick();
        rst_n = 1;
        tick();

        check(register_data_a == 8'h00,
              "Register file reset");

        write_register(3'd1, 8'd10);

        write_register(3'd2, 8'd20);

        source_register_a = 3'd1;
        source_register_b = 3'd2;
        immediate_enable = 0;
        alu_opcode = 4'h0;

        #1;
        check(register_data_a == 8'd10 &&
              register_data_b == 8'd20,
              "Register reads return stored values");

        #1;
        check(execution_result == 8'd30,
              "ALU addition");
        
        check(!zero_flag && !negative_flag,
              "Addition flags");
        alu_opcode = 4'h4;
        #1;
        check(execution_result == (8'd10 ^ 8'd20),
              "ALU XOR");

        alu_opcode = 4'h0;
        immediate_enable = 1;
        immediate_value = 8'd5;
        #1;
        check(execution_result == 8'd15,
              "Immediate operand selection");

        immediate_enable = 0;
        alu_opcode = 4'h0;
        destination_register = 3'd3;
        register_write_enable = 1;
        tick();
        register_write_enable = 0;
        source_register_a = 3'd3;
        #1;
        check(register_data_a == 8'd30,
              "ALU result written to register");

        external_data_enable = 1;
        external_data = 8'hA5;
        #1;
        check(execution_result == 8'hA5,
              "External data overrides ALU result");

        destination_register = 3'd4;
        register_write_enable = 1;
        tick();
        register_write_enable = 0;
        source_register_a = 3'd4;
        external_data_enable = 0;
        #1;
        check(register_data_a == 8'hA5,
              "External data stored in register");

        source_register_a = 3'd1;
        source_register_b = 3'd1;
        alu_opcode = 4'h1;
        immediate_enable = 0;
        #1;
        check(execution_result == 8'h00 && zero_flag, "Subtraction zero flag");

        immediate_enable = 1;
        immediate_value = 8'd20;
        alu_opcode = 4'h1;
        #1;
        check(negative_flag,
              "Negative flag");

        if (errors == 0)
            $display("ALL EXECUTION UNIT TESTS PASSED!");
        else
            $display("EXECUTION UNIT TEST FAILED: %0d errors", errors);

        $finish;
    end

endmodule
