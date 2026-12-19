`timescale 1ns / 1ps
module xcom_execution_unit (
    input wire clk,
    input wire rst_n,
    input wire register_write_enable,
    input wire [2:0] destination_register,
    input wire [2:0] source_register_a,
    input wire [2:0] source_register_b,
    input wire [3:0] alu_opcode,
    input wire immediate_enable,
    input wire [7:0] immediate_value,
    input wire external_data_enable,
    input wire [7:0] external_data,
    output wire [7:0] execution_result,
    output wire carry_flag,
    output wire zero_flag,
    output wire negative_flag,
    output wire overflow_flag,
    output wire [7:0] register_data_a,
    output wire [7:0] register_data_b
);

    wire [7:0] alu_operand_a;
    wire [7:0] alu_operand_b;
    wire [7:0] alu_result;

    wire alu_carry;
    wire alu_zero;
    wire alu_negative;
    wire alu_overflow;

    wire [7:0] selected_operand_a;
    wire [7:0] selected_operand_b;
    wire [7:0] selected_result;

    assign selected_operand_a =
        (immediate_enable && (alu_opcode == 4'hB))
        ? immediate_value
        : register_data_a;

    assign selected_operand_b =
        immediate_enable
        ? immediate_value
        : register_data_b;

    assign alu_operand_a = selected_operand_a;
    assign alu_operand_b = selected_operand_b;

    xcom_register_file register_file(
        .clk(clk),
        .rst_n(rst_n),

        .write_enable(register_write_enable),
        .write_addr(destination_register),
        .write_data(selected_result),

        .read_addr_a(source_register_a),
        .read_addr_b(source_register_b),

        .read_data_a(register_data_a),
        .read_data_b(register_data_b)
    );

    xcom_alu alu(
        .opcode(alu_opcode),

        .operand_a(alu_operand_a),
        .operand_b(alu_operand_b),

        .result(alu_result),

        .carry_flag(alu_carry),
        .zero_flag(alu_zero),
        .negative_flag(alu_negative),
        .overflow_flag(alu_overflow)
    );

    assign selected_result =
        external_data_enable
        ? external_data
        : alu_result;

    assign execution_result = selected_result;

    assign carry_flag = alu_carry;
    assign zero_flag = alu_zero;
    assign negative_flag = alu_negative;
    assign overflow_flag = alu_overflow;

endmodule
