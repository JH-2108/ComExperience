`timescale 1ns / 1ps
module xcom_uart_receiver #(
    parameter CLKS_PER_BIT = 434
)(
    input wire clk,
    input wire rst_n,
    input wire uart_rx,
    output reg [7:0] data_out,
    output reg data_valid,
    output reg busy,
    output reg framing_error
);
    localparam STATE_IDLE  = 2'd0;
    localparam STATE_START = 2'd1;
    localparam STATE_DATA  = 2'd2;
    localparam STATE_STOP  = 2'd3;
    reg [1:0] state;
    reg [15:0] clock_count;
    reg [2:0] bit_index;
    reg rx_sync_1;
    reg rx_sync_2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_sync_1 <= 1'b1;
            rx_sync_2 <= 1'b1;
        end
        else begin
            rx_sync_1 <= uart_rx;
            rx_sync_2 <= rx_sync_1;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= STATE_IDLE;

            clock_count <= 16'd0;
            bit_index <= 3'd0;

            data_out <= 8'd0;
            data_valid <= 1'b0;

            busy <= 1'b0;
            framing_error <= 1'b0;
        end
        else begin
            data_valid <= 1'b0;
            framing_error <= 1'b0;

            case (state)

                STATE_IDLE: begin
                    busy <= 1'b0;
                    clock_count <= 16'd0;
                    bit_index <= 3'd0;

                    if (rx_sync_2 == 1'b0) begin
                        busy <= 1'b1;
                        state <= STATE_START;
                    end
                end

                STATE_START: begin
                    if (clock_count == (CLKS_PER_BIT / 2) - 1) begin
                        clock_count <= 16'd0;

                        if (rx_sync_2 == 1'b0) begin
                            state <= STATE_DATA;
                            bit_index <= 3'd0;
                        end
                        else begin
                            state <= STATE_IDLE;
                        end
                    end
                    else begin
                        clock_count <= clock_count + 1'b1;
                    end
                end

                STATE_DATA: begin
                    if (clock_count == CLKS_PER_BIT - 1) begin
                        clock_count <= 16'd0;

                        data_out[bit_index] <= rx_sync_2;

                        if (bit_index == 3'd7) begin
                            state <= STATE_STOP;
                        end
                        else begin
                            bit_index <= bit_index + 1'b1;
                        end
                    end
                    else begin
                        clock_count <= clock_count + 1'b1;
                    end
                end

                STATE_STOP: begin
                    if (clock_count == CLKS_PER_BIT - 1) begin
                        clock_count <= 16'd0;
                        state <= STATE_IDLE;
                        busy <= 1'b0;

                        if (rx_sync_2 == 1'b1) begin
                            data_valid <= 1'b1;
                        end
                        else begin
                            framing_error <= 1'b1;
                        end
                    end
                    else begin
                        clock_count <= clock_count + 1'b1;
                    end
                end

                default: begin
                    state <= STATE_IDLE;
                    clock_count <= 16'd0;
                    bit_index <= 3'd0;
                    busy <= 1'b0;
                end
            endcase
        end
    end
endmodule
