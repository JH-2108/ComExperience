`timescale 1ns/1ps
module xcom_control_unit (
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
    output reg instruction_execute,
    output reg pc_enable,
    output reg pc_stall,
    output reg busy,
    output reg halted,
    output reg wait_active,
    output reg wait_pin_active
);
    localparam STATE_IDLE = 3'd0;
    localparam STATE_EXECUTE = 3'd1;
    localparam STATE_WAIT = 3'd2;
    localparam STATE_WAIT_PIN = 3'd3;
    localparam STATE_HALTED = 3'd4;
    reg [2:0] state;
    reg [2:0] next_state;
    reg [7:0] wait_counter;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= STATE_IDLE;
            wait_counter <= 8'd0;
        end
        else begin
            state <= next_state;

            if (state == STATE_EXECUTE && wait_instruction) begin
                wait_counter <= wait_cycles;
            end
            else if (state == STATE_WAIT && wait_counter != 8'd0) begin
                wait_counter <= wait_counter - 8'd1;
            end
            else if (state == STATE_IDLE && start) begin
                wait_counter <= 8'd0;
            end
        end
    end
    always @(*) begin
        next_state = state;
        case (state)

            STATE_IDLE: begin
                if (start)
                    next_state = STATE_EXECUTE;
            end
            STATE_EXECUTE: begin

                if (halt_instruction) begin
                    next_state = STATE_HALTED;
                end
                else if (wait_instruction && wait_cycles != 8'd0) begin
                    next_state = STATE_WAIT;
                end
                else if (wait_pin_instruction) begin
                    next_state = STATE_WAIT_PIN;
                end

            end

            STATE_WAIT: begin
                if (wait_counter == 8'd1)
                    next_state = STATE_EXECUTE;
            end

            STATE_WAIT_PIN: begin
                if ((gpio_input & wait_pin_mask) == wait_pin_value)
                    next_state = STATE_EXECUTE;
            end

            STATE_HALTED: begin
                next_state = STATE_HALTED;
            end
            default: begin
                next_state = STATE_IDLE;
            end
        endcase

    end

    always @(*) begin
        instruction_execute = 1'b0;
        pc_enable = 1'b0;
        pc_stall = 1'b0;
        busy = 1'b0;
        halted = 1'b0;
        wait_active = 1'b0;
        wait_pin_active = 1'b0;

        case (state)

            STATE_IDLE: begin
                busy = 1'b0;
            end

            STATE_EXECUTE: begin
                instruction_execute = 1'b1;
                pc_enable = 1'b1;
                busy = 1'b1;
            end

            STATE_WAIT: begin
                pc_stall = 1'b1;
                busy = 1'b1;
                wait_active = 1'b1;
            end

            STATE_WAIT_PIN: begin
                pc_stall = 1'b1;
                busy = 1'b1;
                wait_pin_active = 1'b1;
            end

            STATE_HALTED: begin
                halted = 1'b1;
                busy = 1'b0;
            end

            default: begin
                busy = 1'b0;
            end

        endcase
    end
endmodule
