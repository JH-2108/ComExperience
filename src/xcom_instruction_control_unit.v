`timescale 1ns / 1ps
module xcom_instruction_control_unit(
    input wire clk,
    input wire rst_n,
    input wire start,
    input wire halt_instruction,
    input wire wait_instruction,
    input wire wait_pin_instruction,
    input wire [7:0] wait_cycles,
    input wire [7:0] gpio_input,
    input wire [7:0] wait_pin_mask,
    input wire [7:0] wait_pin_value,
    input wire jump_enable,
    input wire conditional_jump_enable,
    input wire zero_flag,
    input wire [4:0] jump_address,
    output wire instruction_execute,
    output wire busy,
    output wire halted,
    output wire wait_active,
    output wire wait_pin_active,
    output wire [4:0] program_counter
);

    wire pc_enable;
    wire pc_stall;

    wire active_pc_enable;
    wire active_jump_enable;
    wire active_conditional_jump_enable;

    assign active_pc_enable = pc_enable && !halt_instruction;

    assign active_jump_enable =
        instruction_execute && jump_enable && !halted;

    assign active_conditional_jump_enable =
        instruction_execute && conditional_jump_enable && !halted;

    xcom_control_unit control_unit(
        .clk(clk),
        .rst_n(rst_n),
        .start(start),

        .halt_instruction(halt_instruction),
        .wait_instruction(wait_instruction),
        .wait_pin_instruction(wait_pin_instruction),

        .wait_cycles(wait_cycles),
        .gpio_input(gpio_input),
        .wait_pin_mask(wait_pin_mask),
        .wait_pin_value(wait_pin_value),

        .instruction_execute(instruction_execute),
        .pc_enable(pc_enable),
        .pc_stall(pc_stall),

        .busy(busy),
        .halted(halted),

        .wait_active(wait_active),
        .wait_pin_active(wait_pin_active)
    );

    xcom_program_counter pc_unit(
        .clk(clk),
        .rst_n(rst_n),

        .enable(active_pc_enable),
        .stall(pc_stall),
        .halt(halted),

        .jump_enable(active_jump_enable),
        .conditional_jump_enable(active_conditional_jump_enable),
        .zero_flag(zero_flag),
        .jump_address(jump_address),

        .program_counter(program_counter)
    );

endmodule
