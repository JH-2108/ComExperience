`timescale 1ns / 1ps
module xcom_instruction_execute_unit(
    input wire clk,
    input wire rst_n,
    input wire register_write_enable,
    input wire [2:0] destination_register,
    input wire [2:0] source_register_a,
    input wire [2:0] source_register_b,
    input wire [3:0] alu_operation,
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

    xcom_execution_unit execution_unit(
        .clk(clk),
        .rst_n(rst_n),

        .register_write_enable(register_write_enable),
        .destination_register(destination_register),

        .source_register_a(source_register_a),
        .source_register_b(source_register_b),

        .alu_opcode(alu_operation),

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
endmodule
