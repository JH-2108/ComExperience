`timescale 1ns/1ps
module xcom_uart_programmer_tb;
    reg clk;
    reg rst_n;
    reg [7:0] uart_data;
    reg uart_data_valid;
    wire prog_we;
    wire [1:0] prog_engine;
    wire [4:0] prog_addr;
    wire [15:0] prog_data;
    wire [3:0] engine_start;
    integer errors;
    xcom_uart_programmer uut (
        .clk(clk),
        .rst_n(rst_n),
        .uart_data(uart_data),
        .uart_data_valid(uart_data_valid),
        .prog_we(prog_we),
        .prog_engine(prog_engine),
        .prog_addr(prog_addr),
        .prog_data(prog_data),

        .engine_start(engine_start)
    );
    initial clk = 0;
    always #5 clk = ~clk;

    task send_byte;
        input [7:0] value;
        begin
            @(negedge clk);
            uart_data = value;
            uart_data_valid = 1'b1;

            @(negedge clk);
            uart_data_valid = 1'b0;
            uart_data = 8'h00;
        end
    endtask
    initial begin
        rst_n = 0;
        uart_data = 0;
        uart_data_valid = 0;
        errors = 0;
        repeat (4) @(negedge clk);
        rst_n = 1;
        send_byte(8'h01);
        send_byte(8'h02);
        send_byte(8'h1F);
        send_byte(8'h34);
        send_byte(8'h12);
        if (prog_we !== 1'b1) begin
            $display("FAIL: prog_we was not asserted");
            errors = errors + 1;
        end

        if (prog_engine !== 2'd2) begin
            $display("FAIL: Incorrect engine ID");
            errors = errors + 1;
        end

        if (prog_addr !== 5'h1F) begin
            $display("FAIL: Incorrect program address");
            errors = errors + 1;
        end
        if (prog_data !== 16'h1234) begin
            $display("FAIL: Incorrect instruction data");
            errors = errors + 1;
        end
        if (errors == 0)
            $display("PASS: Instruction write");
        send_byte(8'h02);
        send_byte(8'h02);

        if (engine_start !== 4'b0100) begin
            $display("FAIL: Engine 2 start signal incorrect");
            errors = errors + 1;
        end else begin
            $display("PASS: Single engine start");
        end
        send_byte(8'h03);
        if (engine_start !== 4'b1111) begin
            $display("FAIL: Start-all signal incorrect");
            errors = errors + 1;
        end else begin
            $display("PASS: Start all engines");
        end
        if (errors == 0) begin
            $display("");
            $display("XCOM UART PROGRAMMER TEST PASSED");
        end else begin
            $display("");
            $display("XCOM UART PROGRAMMER TEST FAILED: %0d errors", errors);
        end
        $finish;
    end
endmodule
