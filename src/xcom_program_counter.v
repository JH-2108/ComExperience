`timescale 1ns/1ps
module xcom_program_counter (
    input wire clk,
    input wire rst_n,

    input wire enable,
    input wire stall,
    input wire halt,

    input wire jump_enable,
    input wire conditional_jump_enable,
    input wire zero_flag,

    input wire [4:0] jump_address,

    output reg [4:0] program_counter
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            program_counter <= 5'd0;
        end
        else if (halt) begin
            program_counter <= program_counter;
        end
        else if (enable && !stall) begin

            if (jump_enable) begin
                program_counter <= jump_address;
            end
            else if (conditional_jump_enable && zero_flag) begin
                program_counter <= jump_address;
            end
            else begin
                program_counter <= program_counter + 5'd1;
            end
        end
    end
endmodule
