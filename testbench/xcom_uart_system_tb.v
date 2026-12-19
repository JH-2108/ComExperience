`timescale 1ns/1ps
module xcom_uart_system_tb;
    reg clk;
    reg rst_n;
    reg uart_rx;
    reg [31:0] gpio_in;
    wire [31:0] gpio_out;
    wire [31:0] gpio_oe;
    wire [3:0] busy;
    wire [3:0] halted;
    wire [19:0] pc;
    wire uart_framing_error;
    integer errors;
    integer timeout_count;
    localparam UART_BIT_CYCLES = 868;

    xcom_uart_system uut (
        .clk(clk),
        .rst_n(rst_n),
        .uart_rx(uart_rx),
        .gpio_in(gpio_in),
        .gpio_out(gpio_out),
        .gpio_oe(gpio_oe),
        .busy(busy),
        .halted(halted),
        .pc(pc),
        .uart_framing_error(uart_framing_error)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task send_uart_bit;
        input bit_value;
        begin
            @(negedge clk);
            uart_rx = bit_value;

            repeat (UART_BIT_CYCLES)
                @(negedge clk);
        end
    endtask

    task send_uart_byte;
        input [7:0] data;
        integer i;
        begin
            send_uart_bit(1'b0);
            for (i = 0; i < 8; i = i + 1)
                send_uart_bit(data[i]);
            send_uart_bit(1'b1);
        end
    endtask

    task write_instruction;
        input [1:0] engine;
        input [4:0] address;
        input [15:0] instruction;
        begin
            send_uart_byte(8'h01);
            send_uart_byte({6'b000000, engine});
            send_uart_byte({3'b000, address});
            send_uart_byte(instruction[7:0]);
            send_uart_byte(instruction[15:8]);
        end
    endtask

    initial begin
        rst_n = 0;
        uart_rx = 1'b1;
        gpio_in = 32'h00000000;
        errors = 0;
        timeout_count = 0;

        repeat (10)
            @(negedge clk);
        rst_n = 1;
        repeat (100)
            @(negedge clk);

        $display("Programming XCOM through UART...");

        write_instruction(0, 0, 16'h1011);
        write_instruction(0, 1, 16'h4000);
        write_instruction(0, 2, 16'hF000);

        write_instruction(1, 0, 16'h1022);
        write_instruction(1, 1, 16'h4000);
        write_instruction(1, 2, 16'hF000);

        write_instruction(2, 0, 16'h1044);
        write_instruction(2, 1, 16'h4000);
        write_instruction(2, 2, 16'hF000);

        write_instruction(3, 0, 16'h1088);
        write_instruction(3, 1, 16'h4000);
        write_instruction(3, 2, 16'hF000);

        $display("All instructions transmitted.");
        send_uart_byte(8'h03);
        $display("Sent START ALL command.");
        timeout_count = 0;
        while (halted !== 4'b1111 && timeout_count < 10000) begin
            @(negedge clk);
            timeout_count = timeout_count + 1;
        end

        if (halted !== 4'b1111) begin
            $display("FAIL: Engines did not all halt.");
            $display("HALTED = %b", halted);
            errors = errors + 1;
        end else begin
            $display("PASS: All four engines halted.");
        end
        if (gpio_out !== 32'h88442211) begin
            $display("FAIL: Incorrect GPIO output.");
            $display("EXPECTED = 88442211");
            $display("ACTUAL   = %h", gpio_out);
            errors = errors + 1;
        end else begin
            $display("PASS: GPIO output = %h", gpio_out);
        end
        if (gpio_oe !== 32'hFFFFFFFF) begin
            $display("FAIL: Incorrect GPIO output-enable.");
            $display("ACTUAL = %h", gpio_oe);
            errors = errors + 1;
        end else begin
            $display("PASS: All GPIO output-enable bits asserted.");
        end

        if (uart_framing_error !== 1'b0) begin
            $display("WARNING: UART framing error signal is asserted.");
        end
        if (errors == 0) begin
            $display("XCOM END-TO-END UART SYSTEM TEST PASS");
        end else begin
            $display("XCOM END-TO-END TEST FAILED: %0d errors", errors);
        end
        $finish;
    end
endmodule
