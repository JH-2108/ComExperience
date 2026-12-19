`timescale 1ns / 1ps
module xcom_instruction_execute_unit_tb;
    reg clk;
    reg rst_n;
    reg register_write_enable;
    reg [2:0] destination_register;
    reg [2:0] source_register_a;
    reg [2:0] source_register_b;
    reg [3:0] alu_operation;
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

    xcom_instruction_execute_unit dut(
        .clk(clk),
        .rst_n(rst_n),

        .register_write_enable(register_write_enable),
        .destination_register(destination_register),
        .source_register_a(source_register_a),
        .source_register_b(source_register_b),

        .alu_operation(alu_operation),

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
    task write_register;
        input [2:0] reg_addr;
        input [7:0] data;
        begin
            @(negedge clk);
            register_write_enable = 1'b1;
            destination_register = reg_addr;
            source_register_a = 3'd0;
            source_register_b = 3'd0;
            alu_operation = 4'h0;
            immediate_enable = 1'b1;
            immediate_value = data;
            external_data_enable = 1'b0;

            @(negedge clk);
            register_write_enable = 1'b0;
            immediate_enable = 1'b0;
        end
    endtask

    task check;
        input [255:0] test_name;
        input condition;
        begin
            if (condition)
                $display("PASS: %0s", test_name);
            else begin
                $display("FAIL: %0s", test_name);
                errors = errors + 1;
            end
        end
    endtask
    initial begin
        clk = 0;
        rst_n = 0;

        register_write_enable = 0;
        destination_register = 0;
        source_register_a = 0;
        source_register_b = 0;

        alu_operation = 0;

        immediate_enable = 0;
        immediate_value = 0;

        external_data_enable = 0;
        external_data = 0;

        errors = 0;
        $display("XCOM INSTRUCTION EXECUTE UNIT TEST");

        repeat (2) @(negedge clk);
        rst_n = 1;

        write_register(3'd1, 8'd10);
        write_register(3'd2, 8'd20);
        write_register(3'd3, 8'd0);

        source_register_a = 3'd1;
        source_register_b = 3'd2;
        #1;
        check("Register A read", register_data_a == 8'd10);
        check("Register B read", register_data_b == 8'd20);

        @(negedge clk);
        register_write_enable = 1'b1;
        destination_register = 3'd3;
        source_register_a = 3'd1;
        source_register_b = 3'd2;
        alu_operation = 4'h0;
        immediate_enable = 1'b0;
        external_data_enable = 1'b0;

        #1;
        check("ADD execution result", execution_result == 8'd30);

        @(negedge clk);
        register_write_enable = 1'b0;
        source_register_a = 3'd3;
        #1;
        check("ADD register writeback", register_data_a == 8'd30);

        immediate_enable = 1'b1;
        immediate_value = 8'd7;
        source_register_a = 3'd1;
        alu_operation = 4'h0;
        #1;
        check("Immediate operand selection", execution_result == 8'd17);

        immediate_enable = 1'b0;
        source_register_a = 3'd2;
        source_register_b = 3'd1;
        alu_operation = 4'h1;
        #1;
        check("SUB execution result", execution_result == 8'd10);

        alu_operation = 4'h4;
        #1;
        check("XOR execution result", execution_result == (8'd20 ^ 8'd10));

        external_data_enable = 1'b1;
        external_data = 8'hA5;
        #1;
        check("External data selection", execution_result == 8'hA5);

        external_data_enable = 1'b0;
        source_register_a = 3'd1;
        source_register_b = 3'd1;
        alu_operation = 4'h1;
        #1;
        check("Zero flag", zero_flag == 1'b1);

        source_register_a = 3'd1;
        immediate_enable = 1'b1;
        immediate_value = 8'h80;
        alu_operation = 4'h0;
        #1;
        check("Negative flag", negative_flag == 1'b1);

        if (errors == 0)
            $display("ALL INSTRUCTION EXECUTE UNIT TESTS PASSED!");
        else
            $display("INSTRUCTION EXECUTE UNIT TEST FAILED: %0d errors", errors);

        $finish;
    end
endmodule
