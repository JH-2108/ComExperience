module xcom_uart_programmer (
    input wire clk,
    input wire rst_n,
    input wire [7:0] uart_data,
    input wire uart_data_valid,
    output reg prog_we,
    output reg [1:0] prog_engine,
    output reg [4:0] prog_addr,
    output reg [15:0] prog_data,
    output reg [3:0] engine_start
);
    localparam CMD_WRITE = 8'h01;
    localparam CMD_START_ONE = 8'h02;
    localparam CMD_START_ALL = 8'h03;
    localparam STATE_IDLE = 3'd0;
    localparam STATE_WRITE_ENGINE= 3'd1;
    localparam STATE_WRITE_ADDR = 3'd2;
    localparam STATE_WRITE_LOW = 3'd3;
    localparam STATE_WRITE_HIGH = 3'd4;
    localparam STATE_START_ENGINE= 3'd5;
    reg [2:0] state;
    reg [1:0] engine_buffer;
    reg [4:0] address_buffer;
    reg [7:0] data_low_buffer;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= STATE_IDLE;
            engine_buffer  <= 2'd0;
            address_buffer <= 5'd0;
            data_low_buffer<= 8'd0;
            prog_we <= 1'b0;
            prog_engine <= 2'd0;
            prog_addr <= 5'd0;
            prog_data <= 16'd0;
            engine_start <= 4'b0000;
        end else begin
            prog_we <= 1'b0;
            engine_start <= 4'b0000;
            if (uart_data_valid) begin
                case (state)

                    STATE_IDLE: begin
                        case (uart_data)

                            CMD_WRITE: begin
                                state <= STATE_WRITE_ENGINE;
                            end
                            CMD_START_ONE: begin
                                state <= STATE_START_ENGINE;
                            end
                            CMD_START_ALL: begin
                                engine_start <= 4'b1111;
                                state <= STATE_IDLE;
                            end
                            default: begin
                                state <= STATE_IDLE;
                            end

                        endcase
                    end
                    STATE_WRITE_ENGINE: begin
                        if (uart_data <= 8'd3) begin
                            engine_buffer <= uart_data[1:0];
                            state <= STATE_WRITE_ADDR;
                        end else begin
                            state <= STATE_IDLE;
                        end
                    end
                    STATE_WRITE_ADDR: begin
                        if (uart_data <= 8'd31) begin
                            address_buffer <= uart_data[4:0];
                            state <= STATE_WRITE_LOW;
                        end else begin
                            state <= STATE_IDLE;
                        end
                    end
                    STATE_WRITE_LOW: begin
                        data_low_buffer <= uart_data;
                        state <= STATE_WRITE_HIGH;
                    end
                    STATE_WRITE_HIGH: begin
                        prog_engine <= engine_buffer;
                        prog_addr <= address_buffer;
                        prog_data <= {uart_data, data_low_buffer};
                        prog_we <= 1'b1;
                        state <= STATE_IDLE;
                    end
                    STATE_START_ENGINE: begin
                        if (uart_data <= 8'd3) begin
                            engine_start[uart_data[1:0]] <= 1'b1;
                        end
                        state <= STATE_IDLE;
                    end
                    default: begin
                        state <= STATE_IDLE;
                    end
                endcase
            end
        end
    end
endmodule
