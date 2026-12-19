`timescale 1ns / 1ps
module xcom_uart_rx #(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD_RATE = 115200
)(
    input wire clk,
    input wire rst_n,
    input wire rx,
    output reg [7:0] data_out,
    output reg data_valid,
    output reg framing_error
);

    localparam integer CLKS_PER_BIT =
        CLK_FREQ / BAUD_RATE;
    localparam integer HALF_BIT =
        CLKS_PER_BIT / 2;
    localparam integer COUNTER_WIDTH =
        $clog2(CLKS_PER_BIT + 1);
    localparam [1:0]
        IDLE      = 2'd0,
        START_BIT = 2'd1,
        DATA_BITS = 2'd2,
        STOP_BIT  = 2'd3;
    reg [1:0] state;
    reg [COUNTER_WIDTH-1:0] clock_count;
    reg [2:0] bit_index;
    reg [7:0] rx_shift;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state         <= IDLE;
            clock_count   <= 0;
            bit_index     <= 0;
            rx_shift      <= 0;
            data_out      <= 0;
            data_valid    <= 0;
            framing_error <= 0;
        end
        else begin
            data_valid    <= 1'b0;
            framing_error <= 1'b0;
            case (state)
                IDLE: begin
                    clock_count <= 0;
                    bit_index   <= 0;

                    if (rx == 1'b0) begin
                        state <= START_BIT;
                    end
                end
                START_BIT: begin
                    if (clock_count == HALF_BIT - 1) begin
                        clock_count <= 0;

                        // Confirm that the start bit
                        // is still low at its midpoint.
                        if (rx == 1'b0) begin
                            state <= DATA_BITS;
                        end
                        else begin
                            state <= IDLE;
                        end
                    end
                    else begin
                        clock_count <= clock_count + 1'b1;
                    end
                end
                DATA_BITS: begin
                    if (clock_count == CLKS_PER_BIT - 1) begin
                        clock_count <= 0;

                        // UART transmits least significant
                        // bit first.
                        rx_shift[bit_index] <= rx;

                        if (bit_index == 3'd7) begin
                            bit_index <= 0;
                            state <= STOP_BIT;
                        end
                        else begin
                            bit_index <= bit_index + 1'b1;
                        end
                    end
                    else begin
                        clock_count <= clock_count + 1'b1;
                    end
                end
                STOP_BIT: begin
                    if (clock_count == CLKS_PER_BIT - 1) begin
                        clock_count <= 0;
                        state <= IDLE;

                        if (rx == 1'b1) begin
                            data_out   <= rx_shift;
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
                    state <= IDLE;
                    clock_count <= 0;
                end
            endcase
        end
    end
endmodule
