`timescale 1ns / 1ps
module xcom_instruction_pipeline(
    input wire clk,
    input wire rst_n,
    input wire start,
    input wire program_write_enable,
    input wire [4:0] program_write_address,
    input wire [15:0] program_write_data,
    input wire [7:0] gpio_input,
    output reg [7:0] gpio_output,
    output wire busy,
    output wire halted,
    output wire [4:0] program_counter
);
    wire [15:0] instruction_data;
    wire [4:0] instruction_address;

    wire [3:0] opcode;
    wire [2:0] destination_register;
    wire [2:0] source_register_a;
    wire [2:0] source_register_b;

    wire [7:0] immediate_value;
    wire [4:0] memory_address;

    wire [3:0] alu_operation;

    wire decoded_register_write_enable;
    wire immediate_enable;

    wire memory_read_enable;
    wire memory_write_enable;

    wire gpio_input_enable;
    wire gpio_output_enable;

    wire jump_enable;
    wire conditional_jump_enable;

    wire wait_enable;
    wire wait_pin_enable;

    wire bit_set_enable;
    wire bit_clear_enable;

    wire halt_enable;
    wire valid_instruction;

    wire instruction_execute;
    wire wait_active;
    wire wait_pin_active;

    wire data_write_enable;
    wire [4:0] data_address;
    wire [7:0] data_write_data;
    wire [7:0] data_read_data;

    wire [7:0] register_data_a;
    wire [7:0] register_data_b;

    wire [7:0] execution_result;
    wire carry_flag;
    wire zero_flag;
    wire negative_flag;
    wire overflow_flag;

    wire register_write_enable;
    wire [2:0] writeback_destination;
    wire writeback_external_data_enable;
    wire [7:0] writeback_data;

    wire external_data_enable;
    wire [7:0] external_data;

    xcom_instruction_fetch_unit fetch_unit(
        .clk(clk),
        .program_counter(program_counter),

        .program_write_enable(program_write_enable),
        .program_write_address(program_write_address),
        .program_write_data(program_write_data),

        .instruction_data(instruction_data),
        .instruction_address(instruction_address)
    );

    xcom_instruction_decode_unit decode_unit(
        .instruction_data(instruction_data),

        .opcode(opcode),
        .destination_register(destination_register),
        .source_register_a(source_register_a),
        .source_register_b(source_register_b),

        .immediate_value(immediate_value),
        .memory_address(memory_address),

        .alu_operation(alu_operation),

        .register_write_enable(decoded_register_write_enable),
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

    xcom_instruction_control_unit instruction_control(
        .clk(clk),
        .rst_n(rst_n),
        .start(start),

        .halt_instruction(halt_enable),
        .wait_instruction(wait_enable),
        .wait_pin_instruction(wait_pin_enable),

        .wait_cycles(immediate_value),
        .gpio_input(gpio_input),

        .wait_pin_mask(8'hFF),
        .wait_pin_value(immediate_value),

        .jump_enable(jump_enable),
        .conditional_jump_enable(conditional_jump_enable),

        .zero_flag(zero_flag),
        .jump_address(memory_address),

        .instruction_execute(instruction_execute),
        .busy(busy),
        .halted(halted),

        .wait_active(wait_active),
        .wait_pin_active(wait_pin_active),

        .program_counter(program_counter)
    );

    xcom_instruction_memory_stage memory_stage(
        .memory_read_enable(memory_read_enable && instruction_execute),
        .memory_write_enable(memory_write_enable && instruction_execute),

        .memory_address(memory_address),
        .register_data(register_data_a),

        .memory_read_data(data_read_data),

        .data_write_enable(data_write_enable),
        .data_address(data_address),
        .data_write_data(data_write_data),

        .external_data_enable(),
        .external_data()
    );

    xcom_data_ram data_memory(
        .clk(clk),

        .write_enable(data_write_enable),
        .write_address(data_address),

        .read_address(memory_address),

        .write_data(data_write_data),
        .read_data(data_read_data)
    );

    xcom_instruction_writeback_stage writeback_stage(
        .decoded_register_write_enable(
            decoded_register_write_enable && instruction_execute
        ),

        .memory_read_enable(memory_read_enable && instruction_execute),

        .destination_register_in(destination_register),

        .alu_result(execution_result),
        .memory_read_data(data_read_data),

        .register_write_enable(register_write_enable),
        .destination_register_out(writeback_destination),

        .external_data_enable(writeback_external_data_enable),
        .writeback_data(writeback_data)
    );

    assign external_data_enable =
        writeback_external_data_enable ||
        (gpio_input_enable && instruction_execute);

    assign external_data =
        gpio_input_enable ? gpio_input : data_read_data;

    xcom_instruction_execute_unit execute_unit(
        .clk(clk),
        .rst_n(rst_n),

        .register_write_enable(register_write_enable),
        .destination_register(writeback_destination),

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

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            gpio_output <= 8'h00;
        end
        else if (instruction_execute && gpio_output_enable) begin
            gpio_output <= register_data_a;
        end
        else if (instruction_execute && bit_set_enable) begin
            gpio_output <= gpio_output | immediate_value;
        end
        else if (instruction_execute && bit_clear_enable) begin
            gpio_output <= gpio_output & ~immediate_value;
        end
    end
endmodule
