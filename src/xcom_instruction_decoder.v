`timescale 1ns/1ps
module xcom_instruction_decoder (
    input wire [15:0] instruction,

    output reg [3:0] opcode,
    output reg [2:0] destination_register,
    output reg [2:0] source_register_a,
    output reg [2:0] source_register_b,

    output reg [7:0] immediate_value,
    output reg [4:0] memory_address,

    output reg [3:0] alu_operation,

    output reg register_write_enable,
    output reg immediate_enable,

    output reg memory_read_enable,
    output reg memory_write_enable,

    output reg gpio_input_enable,
    output reg gpio_output_enable,

    output reg jump_enable,
    output reg conditional_jump_enable,

    output reg wait_enable,
    output reg wait_pin_enable,

    output reg bit_set_enable,
    output reg bit_clear_enable,

    output reg halt_enable,
    output reg valid_instruction
);

    localparam OP_NOP = 4'h0;
    localparam OP_LDI = 4'h1;
    localparam OP_MOV = 4'h2;
    localparam OP_IN = 4'h3;
    localparam OP_OUT= 4'h4;
    localparam OP_WAIT = 4'h5;
    localparam OP_JMP = 4'h6;
    localparam OP_JZ = 4'h7;
    localparam OP_SET= 4'h8;
    localparam OP_CLR = 4'h9;
    localparam OP_WAITPIN = 4'hA;
    localparam OP_XOR = 4'hB;
    localparam OP_ADD  = 4'hC;
    localparam OP_STORE = 4'hD;
    localparam OP_LOAD = 4'hE;
    localparam OP_HALT = 4'hF;

    localparam ALU_ADD = 4'h0;
    localparam ALU_SUB = 4'h1;
    localparam ALU_XOR = 4'h4;
    localparam ALU_MOV = 4'hB;

    always @(*) begin

        opcode = instruction[15:12];

        destination_register = instruction[11:9];
        source_register_a = instruction[8:6];
        source_register_b = instruction[5:3];

        immediate_value = instruction[7:0];
        memory_address = instruction[4:0];

        alu_operation = ALU_MOV;

        register_write_enable = 1'b0;
        immediate_enable = 1'b0;

        memory_read_enable = 1'b0;
        memory_write_enable = 1'b0;

        gpio_input_enable = 1'b0;
        gpio_output_enable = 1'b0;

        jump_enable = 1'b0;
        conditional_jump_enable = 1'b0;

        wait_enable = 1'b0;
        wait_pin_enable = 1'b0;

        bit_set_enable = 1'b0;
        bit_clear_enable = 1'b0;

        halt_enable = 1'b0;
        valid_instruction = 1'b1;

        case (opcode)

            OP_NOP: begin
            end

            OP_LDI: begin
                register_write_enable = 1'b1;
                immediate_enable = 1'b1;
            end

            OP_MOV: begin
                register_write_enable = 1'b1;
                alu_operation = ALU_MOV;
            end

            OP_IN: begin
                register_write_enable = 1'b1;
                gpio_input_enable = 1'b1;
            end

            OP_OUT: begin
                gpio_output_enable = 1'b1;
            end

            OP_WAIT: begin
                wait_enable = 1'b1;
            end

            OP_JMP: begin
                jump_enable = 1'b1;
            end

            OP_JZ: begin
                conditional_jump_enable = 1'b1;
            end

            OP_SET: begin
                bit_set_enable = 1'b1;
            end

            OP_CLR: begin
                bit_clear_enable = 1'b1;
            end

            OP_WAITPIN: begin
                wait_pin_enable = 1'b1;
            end
            OP_XOR: begin
                register_write_enable = 1'b1;
                alu_operation = ALU_XOR;
            end
            OP_ADD: begin
                register_write_enable = 1'b1;
                alu_operation = ALU_ADD;
            end
            OP_STORE: begin
                memory_write_enable = 1'b1;
            end
            OP_LOAD: begin
                memory_read_enable = 1'b1;
                register_write_enable = 1'b1;
            end
            OP_HALT: begin
                halt_enable = 1'b1;
            end
            default: begin
                valid_instruction = 1'b0;
                halt_enable = 1'b1;
            end

        endcase
    end
endmodule
