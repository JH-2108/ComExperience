`timescale 1ns/1ps
module xcom_instruction_decoder_tb;
    reg [15:0] instruction;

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

    xcom_instruction_decoder uut (
        .instruction(instruction),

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

    initial begin
        errors = 0;
        instruction = 16'h0000;
        $display("XCOM INSTRUCTION DECODER TEST");

        instruction = 16'h0000;
        #1;
        check(valid_instruction && !register_write_enable && !halt_enable,
              "NOP decoding");

        instruction = 16'h1BA5;
        #1;
        check(register_write_enable && immediate_enable &&
              destination_register == 3'd5 &&
              immediate_value == 8'hA5,
              "LDI register and immediate decoding");

        instruction = 16'h2548;
        #1;
        check(register_write_enable && alu_operation == 4'hB,
              "MOV control signals");

        instruction = 16'h3600;
        #1;
        check(register_write_enable && gpio_input_enable,
              "GPIO input decoding");

        instruction = 16'h4400;
        #1;
        check(gpio_output_enable && !register_write_enable,
              "GPIO output decoding");

        instruction = 16'h500A;
        #1;
        check(wait_enable && immediate_value == 8'h0A,
              "WAIT decoding");

        instruction = 16'h6005;
        #1;
        check(jump_enable && !conditional_jump_enable,
              "JMP decoding");

        instruction = 16'h7003;
        #1;
        check(conditional_jump_enable && !jump_enable,
              "JZ decoding");

        instruction = 16'h8001;
        #1;
        check(bit_set_enable,
              "SET decoding");

        instruction = 16'h9002;
        #1;
        check(bit_clear_enable,
              "CLR decoding");

        instruction = 16'hA001;
        #1;
        check(wait_pin_enable,
              "WAITPIN decoding");

        instruction = 16'hB000;
        #1;
        check(register_write_enable && alu_operation == 4'h4,
              "XOR decoding");

        instruction = 16'hC000;
        #1;
        check(register_write_enable && alu_operation == 4'h0,
              "ADD decoding");

        instruction = 16'hD01F;
        #1;
        check(memory_write_enable && memory_address == 5'd31,
              "STORE decoding");

        instruction = 16'hE01F;
        #1;
        check(memory_read_enable && register_write_enable &&
              memory_address == 5'd31,
              "LOAD decoding");

        instruction = 16'hF000;
        #1;
        check(halt_enable,
              "HALT decoding");

        if (errors == 0)
            $display("ALL DECODER TESTS PASSED");
        else
            $display("DECODER TEST FAILED: %0d errors", errors);

        $finish;
    end
endmodule
