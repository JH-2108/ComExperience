`timescale 1ns / 1ps
module xcom_engine (
    input wire clk,
    input wire rst_n,
    input wire start,
    input wire prog_we,
    input wire [4:0] prog_addr,
    input wire [15:0] prog_data,
    input wire [7:0] gpio_in,
    output reg [7:0] gpio_out,
    output reg [7:0] gpio_oe,
    output reg busy,
    output reg halted,
    output reg [4:0] pc
);
    reg [15:0] program_mem [0:31];
    reg [7:0] regs [0:7];
    reg [15:0] instruction;
    reg [3:0] opcode;

    reg [11:0] wait_count;
    integer i;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc <= 5'd0;
            gpio_out <= 8'd0;
            gpio_oe <= 8'd0;
            busy <= 1'b0;
            halted <= 1'b0;
            wait_count <= 12'd0;

            for (i = 0; i < 8; i = i + 1)
                regs[i] <= 8'd0;
        end
        else begin

            if (prog_we)
                program_mem[prog_addr] <= prog_data;

            if (start && !busy) begin
                pc <= 5'd0;
                busy <= 1'b1;
                halted <= 1'b0;
                wait_count <= 12'd0;
            end
            else if (busy) begin

                if (wait_count != 12'd0) begin
                    wait_count <= wait_count - 1'b1;
                end
                else begin
                    instruction = program_mem[pc];
                    opcode = instruction[15:12];

                    case (opcode)

                    4'h0: begin
                        pc <= pc + 1'b1;
                    end

                    4'h1: begin
                        regs[instruction[11:9]] <= instruction[7:0];
                        pc <= pc + 1'b1;
                    end

                    4'h2: begin
                        regs[instruction[11:9]] <= regs[instruction[8:6]];
                        pc <= pc + 1'b1;
                    end

                    4'h3: begin
                        regs[instruction[11:9]] <= gpio_in;
                        pc <= pc + 1'b1;
                    end

                    4'h4: begin
                        gpio_out <= regs[instruction[11:9]];
                        gpio_oe <= 8'hFF;
                        pc <= pc + 1'b1;
                    end

                    4'h5: begin
                        wait_count <= instruction[11:0];
                        pc <= pc + 1'b1;
                    end

                    4'h6: begin
                        pc <= instruction[4:0];
                    end

                    4'h7: begin
                        if (regs[instruction[11:9]] == 8'd0)
                            pc <= instruction[4:0];
                        else
                            pc <= pc + 1'b1;
                    end

                    4'h8: begin
                        gpio_out[instruction[2:0]] <= 1'b1;
                        gpio_oe[instruction[2:0]] <= 1'b1;
                        pc <= pc + 1'b1;
                    end

                    4'h9: begin
                        gpio_out[instruction[2:0]] <= 1'b0;
                        gpio_oe[instruction[2:0]] <= 1'b1;
                        pc <= pc + 1'b1;
                    end

                    4'hA: begin
                        if (gpio_in[instruction[2:0]] == instruction[8])
                            pc <= pc + 1'b1;
                    end

                    4'hB: begin
                        regs[instruction[11:9]] <=
                            regs[instruction[11:9]] ^
                            regs[instruction[8:6]];
                        pc <= pc + 1'b1;
                    end

                    4'hC: begin
                        regs[instruction[11:9]] <=
                            regs[instruction[11:9]] +
                            regs[instruction[8:6]];
                        pc <= pc + 1'b1;
                    end

                    4'hD: begin
                        case (instruction[8:6])

                            3'b000: begin
                                regs[instruction[11:9]] <=
                                    regs[instruction[11:9]] << 1;
                                pc <= pc + 1'b1;
                            end

                            3'b001: begin
                                regs[instruction[11:9]] <=
                                    regs[instruction[11:9]] >> 1;
                                pc <= pc + 1'b1;
                            end

                            3'b010: begin
                                regs[instruction[11:9]] <= {
                                    regs[instruction[5:3]][0],
                                    regs[instruction[11:9]][7:1]
                                };
                                pc <= pc + 1'b1;
                            end

                            default: begin
                                busy <= 1'b0;
                                halted <= 1'b1;
                            end

                        endcase
                    end

                    4'hE: begin
                        case (instruction[8:6])

                            3'b000: begin
                                regs[instruction[11:9]] <=
                                    regs[instruction[11:9]] &
                                    regs[instruction[5:3]];
                                pc <= pc + 1'b1;
                            end

                            3'b001: begin
                                gpio_out[instruction[2:0]] <=
                                    regs[instruction[11:9]][0];
                                gpio_oe[instruction[2:0]] <= 1'b1;
                                pc <= pc + 1'b1;
                            end

                            3'b010: begin
                                regs[instruction[11:9]] <= {
                                    7'd0, gpio_in[instruction[2:0]]
                                };
                                pc <= pc + 1'b1;
                            end

                            default: begin
                                busy <= 1'b0;
                                halted <= 1'b1;
                            end

                        endcase
                    end

                    4'hF: begin
                        busy <= 1'b0;
                        halted <= 1'b1;
                    end

                    default: begin
                        busy <= 1'b0;
                        halted <= 1'b1;
                    end

                    endcase
                end
            end
        end
    end

endmodule
