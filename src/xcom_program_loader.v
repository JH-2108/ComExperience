`timescale 1ns / 1ps
module xcom_program_loader (
    input wire clk,
    input wire rst_n,

    input wire load_enable,
    input wire [15:0] load_data,
    input wire load_done,

    output reg program_write_enable,
    output reg [4:0] program_write_address,
    output reg [15:0] program_write_data,

    output reg program_ready,
    output reg [5:0] words_loaded
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            program_write_enable <= 1'b0;
            program_write_address <= 5'd0;
            program_write_data <= 16'd0;
            program_ready <= 1'b0;
            words_loaded <= 6'd0;
        end
        else begin
            program_write_enable <= 1'b0;

            if (load_enable && !program_ready && words_loaded < 6'd32) begin
                program_write_enable <= 1'b1;
                program_write_address <= words_loaded[4:0];
                program_write_data <= load_data;
                words_loaded <= words_loaded + 1'b1;
            end
            if (load_done) begin
                program_ready <= 1'b1;
            end
        end
    end
endmodule
