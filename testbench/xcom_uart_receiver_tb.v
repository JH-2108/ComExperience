`timescale 1ns / 1ps
module xcom_uart_receiver_tb;
    localparam CLKS_PER_BIT = 434;
    reg clk;
    reg rst_n;
    reg uart_rx;
    wire [7:0] data_out;
    wire data_valid;
    wire busy;
    wire framing_error;
    integer received_count;
    integer framing_error_count;
    integer errors;

    reg [7:0] last_received;

    xcom_uart_receiver #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .uart_rx(uart_rx),
        .data_out(data_out),
        .data_valid(data_valid),
        .busy(busy),
        .framing_error(framing_error)
    );

    always #10 clk = ~clk;

    always @(posedge clk) begin
        if (rst_n) begin
            if (data_valid) begin
                received_count = received_count + 1;
                last_received = data_out;

                $display("RECEIVED BYTE: %h", data_out);
            end

            if (framing_error) begin
                framing_error_count = framing_error_count + 1;

                $display("FRAMING ERROR DETECTED");
            end
        end
    end

    task send_uart_byte;
        input [7:0] data;
        input stop_bit;

        integer i;

        begin
            uart_rx = 1'b1;
            repeat (CLKS_PER_BIT) @(negedge clk);

            uart_rx = 1'b0;
            repeat (CLKS_PER_BIT) @(negedge clk);

            for (i = 0; i < 8; i = i + 1) begin
                uart_rx = data[i];
                repeat (CLKS_PER_BIT) @(negedge clk);
            end

            uart_rx = stop_bit;
            repeat (CLKS_PER_BIT) @(negedge clk);

            uart_rx = 1'b1;
            repeat (CLKS_PER_BIT) @(negedge clk);
        end
    endtask
    initial begin
        clk = 0;
        rst_n = 0;
        uart_rx = 1'b1;

        received_count = 0;
        framing_error_count = 0;
        last_received = 0;
        errors = 0;
        $display("XCOM UART RECEIVER TEST");

        repeat (5) @(negedge clk);
        rst_n = 1;

        $display("TEST 1: UART BYTE A5");

        send_uart_byte(8'hA5, 1'b1);

        if (received_count == 1 && last_received == 8'hA5) begin
            $display("PASS: Correctly received A5");
        end
        else begin
            $display("FAIL: A5 reception");
            errors = errors + 1;
        end

        $display("TEST 2: UART BYTE 3C");

        send_uart_byte(8'h3C, 1'b1);

        if (received_count == 2 && last_received == 8'h3C) begin
            $display("PASS: Correctly received 3C");
        end
        else begin
            $display("FAIL: 3C reception");
            errors = errors + 1;
        end

        $display("TEST 3: INVALID STOP BIT");
        send_uart_byte(8'h55, 1'b0);

        if (framing_error_count == 1) begin
            $display("PASS: Framing error detected");
        end
        else begin
            $display("FAIL: Framing error not detected");
            errors = errors + 1;
        end

        $display("TOTAL RECEIVED BYTES = %0d", received_count);
        $display("TOTAL FRAMING ERRORS = %0d", framing_error_count);

        if (errors == 0) begin
            $display("ALL XCOM UART RECEIVER TESTS PASSED!");
        end
        else begin
            $display("UART RECEIVER TESTS FAILED: %0d errors", errors);
        end

        $finish;
    end
endmodule
