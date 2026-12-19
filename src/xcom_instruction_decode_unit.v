`timescale 1ns / 1ps
module xcom_instruction_decode_unit(
    input wire [15:0] instruction_data,

    output wire [3:0] opcode,
    output wire [2:0] destination_register,
    output wire [2:0] source_register_a,
    output wire [2:0] source_register_b,

    output wire [7:0] immediate_value,
    output wire [4:0] memory_address,

    output wire [3:0] alu_operation,

    output wire register_write_enable,
    output wire immediate_enable,

    output wire memory_read_enable,
    output wire memory_write_enable,

    output wire gpio_input_enable,
    output wire gpio_output_enable,

    output wire jump_enable,
    output wire conditional_jump_enable,

    output wire wait_enable,
    output wire wait_pin_enable,

    output wire bit_set_enable,
    output wire bit_clear_enable,

    output wire halt_enable,
    output wire valid_instruction
);

    xcom_instruction_decoder decoder(
        .instruction(instruction_data),

        .opcode(opcode),
        .destination_register(destination_register),
        .source_register_a(source_register_a),
        .source_register_b(source_register_b),

        .immediate_value(immediate_value),
        .memory_address(memory_address),

        .alu_operation(alu_operation),

        .register_write_enable(register_write_enable),
        .immediate_enable(immediate_enable),

        .memory_read_enable(memory_read_enable),
        .memory_write_enable(memory_write_enable),

        .gpio_input_enable(gpio_input_enable),
        .gpio_output_enable(gpio_output_enable),

        .jump_enable(jump_enable),
        .conditional_jump_enable(conditional_jump_enable),

        .wait_enable(wait_enable),
        .wait_pin_enable(wait_pin_enable),

        .bit_set_enable(bit_set_enable),
        .bit_clear_enable(bit_clear_enable),

        .halt_enable(halt_enable),
        .valid_instruction(valid_instruction)
    );

endmodule
