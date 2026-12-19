`timescale 1ns / 1ps
module xcom_instruction_decode_unit_tb;
    reg [15:0] instruction_data;
    wire [3:0] opcode;
    wire [2:0] destination_register;
    wire [2:0] source_register_a;
    wire [2:0] source_register_b;
    wire [7:0] immediate_value;
    wire [4:0] memory_address;
    wire [3:0] alu_operation;

    wire register_write_enable;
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

    integer errors;

    xcom_instruction_decode_unit dut(
        .instruction_data(instruction_data),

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

    task check;
        input [255:0] test_name;
        input condition;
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

    initial begin
        instruction_data = 16'h0000;
        errors = 0;

        $display("XCOM INSTRUCTION DECODE UNIT TEST");

        instruction_data = 16'h1BA5;
        #1;
        check("LDI opcode", opcode == 4'h1);
        check("LDI destination register", destination_register == 3'd5);
        check("LDI immediate value", immediate_value == 8'hA5);
        check("LDI register write enable", register_write_enable == 1'b1);
        check("LDI immediate enable", immediate_enable == 1'b1);
        check("LDI valid instruction", valid_instruction == 1'b1);

        instruction_data = 16'h2650;
        #1;
        check("MOV opcode", opcode == 4'h2);
        check("MOV destination register", destination_register == 3'd3);
        check("MOV source register A", source_register_a == 3'd1);
        check("MOV register write enable", register_write_enable == 1'b1);
        check("MOV ALU operation", alu_operation == 4'hB);

        instruction_data = 16'h3800;
        #1;
        check("IN opcode", opcode == 4'h3);
        check("IN register write enable", register_write_enable == 1'b1);
        check("IN GPIO input enable", gpio_input_enable == 1'b1);

        instruction_data = 16'h4000;
        #1;
        check("OUT opcode", opcode == 4'h4);
        check("OUT GPIO output enable", gpio_output_enable == 1'b1);

        instruction_data = 16'h5005;
        #1;
        check("WAIT opcode", opcode == 4'h5);
        check("WAIT enable", wait_enable == 1'b1);

        instruction_data = 16'h6007;
        #1;
        check("JMP enable", jump_enable == 1'b1);

        instruction_data = 16'h7007;
        #1;
        check("JZ conditional jump enable", conditional_jump_enable == 1'b1);

        instruction_data = 16'h8001;
        #1;
        check("SET bit enable", bit_set_enable == 1'b1);

        instruction_data = 16'h9001;
        #1;
        check("CLR bit enable", bit_clear_enable == 1'b1);

        instruction_data = 16'hA001;
        #1;
        check("WAITPIN enable", wait_pin_enable == 1'b1);

        instruction_data = 16'hB000;
        #1;
        check("XOR register write enable", register_write_enable == 1'b1);
        check("XOR ALU operation", alu_operation == 4'h4);

        instruction_data = 16'hC000;
        #1;
        check("ADD register write enable", register_write_enable == 1'b1);
        check("ADD ALU operation", alu_operation == 4'h0);

        instruction_data = 16'hD000;
        #1;
        check("STORE memory write enable", memory_write_enable == 1'b1);

        instruction_data = 16'hE000;
        #1;
        check("LOAD memory read enable", memory_read_enable == 1'b1);
        check("LOAD register write enable", register_write_enable == 1'b1);

        instruction_data = 16'hF000;
        #1;
        check("HALT enable", halt_enable == 1'b1);

        instruction_data = 16'h0000;
        #1;
        check("NOP valid instruction", valid_instruction == 1'b1);
        check("NOP register write disabled", register_write_enable == 1'b0);
        check("NOP halt disabled", halt_enable == 1'b0);

        if (errors == 0)
            $display("ALL INSTRUCTION DECODE UNIT TESTS PASSED!");
        else
            $display("INSTRUCTION DECODE UNIT TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
