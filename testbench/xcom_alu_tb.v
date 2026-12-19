`timescale 1ns/1ps
module xcom_alu_tb;
    reg [3:0] opcode;
    reg [7:0] operand_a;
    reg [7:0] operand_b;
    wire [7:0] result;
    wire carry_flag;
    wire zero_flag;
    wire negative_flag;
    wire overflow_flag;
    integer errors;
    xcom_alu uut (
        .opcode(opcode),
        .operand_a(operand_a),
        .operand_b(operand_b),
        .result(result),
        .carry_flag(carry_flag),
        .zero_flag(zero_flag),
        .negative_flag(negative_flag),
        .overflow_flag(overflow_flag)
    );
    task check_result;
        input [7:0] expected;
        input [127:0] test_name;
        begin
            #10;

            if (result !== expected) begin
                $display("FAIL: %0s expected=%h actual=%h",
                         test_name, expected, result);
                errors = errors + 1;
            end else begin
                $display("PASS: %0s result=%h",
                         test_name, result);
            end
        end
    endtask
    initial begin
        opcode = 0;
        operand_a = 0;
        operand_b = 0;
        errors = 0;

        opcode = 4'h0;
        operand_a = 8'h10;
        operand_b = 8'h20;
        check_result(8'h30, "ADD");

        opcode = 4'h1;
        operand_a = 8'h50;
        operand_b = 8'h20;
        check_result(8'h30, "SUB");

        opcode = 4'h2;
        operand_a = 8'hF0;
        operand_b = 8'h0F;
        check_result(8'h00, "AND");

        opcode = 4'h3;
        operand_a = 8'hF0;
        operand_b = 8'h0F;
        check_result(8'hFF, "OR");

        opcode = 4'h4;
        operand_a = 8'hAA;
        operand_b = 8'hFF;
        check_result(8'h55, "XOR");

        opcode = 4'h5;
        operand_a = 8'h0F;
        check_result(8'hF0, "NOT");

        opcode = 4'h6;
        operand_a = 8'h81;
        check_result(8'h02, "SHL");

        opcode = 4'h7;
        operand_a = 8'h81;
        check_result(8'h40, "SHR");

        opcode = 4'h8;
        operand_a = 8'h10;
        operand_b = 8'h10;
        check_result(8'h00, "CMP");

        opcode = 4'h9;
        operand_a = 8'hFF;
        check_result(8'h00, "INC");

        opcode = 4'hA;
        operand_a = 8'h00;
        check_result(8'hFF, "DEC");

        opcode = 4'hB;
        operand_a = 8'h5A;
        check_result(8'h5A, "MOV");

        opcode = 4'hC;
        operand_a = 8'h10;
        operand_b = 8'h10;
        check_result(8'h00, "MUL");

        opcode = 4'h0;
        operand_a = 8'h7F;
        operand_b = 8'h01;
        #10;

        if (result !== 8'h80 || overflow_flag !== 1'b1) begin
            $display("FAIL: ADD overflow");
            errors = errors + 1;
        end else begin
            $display("PASS: ADD overflow");
        end

        opcode = 4'h0;
        operand_a = 8'hFF;
        operand_b = 8'h01;
        #10;
        if (result !== 8'h00 || carry_flag !== 1'b1) begin
            $display("FAIL: ADD carry");
            errors = errors + 1;
        end else begin
            $display("PASS: ADD carry");
        end
        opcode = 4'h1;
        operand_a = 8'h00;
        operand_b = 8'h01;
        #10;
        if (result !== 8'hFF || carry_flag !== 1'b0) begin
            $display("FAIL: SUB borrow");
            errors = errors + 1;
        end else begin
            $display("PASS: SUB borrow");
        end
        opcode = 4'h2;
        operand_a = 8'hF0;
        operand_b = 8'h0F;
        #10;

        if (zero_flag !== 1'b1) begin
            $display("FAIL: Zero flag");
            errors = errors + 1;
        end else begin
            $display("PASS: Zero flag");
        end

        opcode = 4'hB;
        operand_a = 8'h80;
        #10;

        if (negative_flag !== 1'b1) begin
            $display("FAIL: Negative flag");
            errors = errors + 1;
        end else begin
            $display("PASS: Negative flag");
        end
        if (errors == 0)
            $display("XCOM ALU TEST PASSED");
        else
            $display("XCOM ALU TEST FAILED: %0d errors", errors);

        $finish;
    end
endmodule
