`timescale 1ns / 1ps
module xcom_uart_rx_all_bytes_tb;
    reg clk = 0;
    reg rst_n = 0;
    reg start = 0;
    reg prog_we = 0;

    reg [4:0] prog_addr = 0;
    reg [15:0] prog_data = 0;
    reg [7:0] gpio_in = 8'h01;

    wire [7:0] gpio_out;
    wire [7:0] gpio_oe;
    wire busy;
    wire halted;
    wire [4:0] pc;

    integer bit_index;
    integer byte_value;
    integer passed;

    reg [7:0] expected_data;

    xcom_engine dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .prog_we(prog_we),
        .prog_addr(prog_addr),
        .prog_data(prog_data),
        .gpio_in(gpio_in),
        .gpio_out(gpio_out),
        .gpio_oe(gpio_oe),
        .busy(busy),
        .halted(halted),
        .pc(pc)
    );

    always #10 clk = ~clk;

    task load_instruction;
        input [4:0] address;
        input [15:0] instruction;
        begin
            @(negedge clk);
            prog_we = 1;
            prog_addr = address;
            prog_data = instruction;

            @(negedge clk);
            prog_we = 0;
        end
    endtask

    task uart_bit;
        input bit_value;
        input integer duration;
        begin
            @(negedge clk);
            gpio_in[0] = bit_value;

            repeat (duration)
                @(posedge clk);
        end
    endtask

    task uart_send_byte;
        input [7:0] data;
        input integer duration;
        begin
            uart_bit(1'b0, duration);

            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1)
                uart_bit(data[bit_index], duration);

            uart_bit(1'b1, duration);
        end
    endtask

    initial begin
        $dumpfile("compiled/xcom_uart_rx_all_bytes.vcd");
        $dumpvars(0, xcom_uart_rx_all_bytes_tb);

        passed = 0;

        #40;
        rst_n = 1;

        load_instruction(0, 16'hA000);
        load_instruction(1, 16'h5289);
        load_instruction(2, 16'h3200);
        load_instruction(3, 16'hD088);

        for (integer k = 0; k < 8; k = k + 1) begin
            load_instruction(4 + k*3, 16'h51AF);
            load_instruction(5 + k*3, 16'h3200);
            load_instruction(6 + k*3, 16'hD088);
        end

        load_instruction(25, 16'h51AF);
        load_instruction(26, 16'hE280);
        load_instruction(27, 16'h721E);
        load_instruction(28, 16'h4000);
        load_instruction(29, 16'h6000);
        load_instruction(30, 16'hF000);

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        repeat (20)
            @(posedge clk);

        $display("XCOM UART RX EXHAUSTIVE BYTE TEST");

        for (byte_value = 0; byte_value < 256; byte_value = byte_value + 1) begin
            expected_data = byte_value[7:0];

            uart_send_byte(expected_data, 434);

            repeat (500)
                @(posedge clk);

            if (gpio_oe != 8'hFF) begin
                $display("FAIL: Receiver never asserted GPIO output enable");
                $fatal;
            end

            if (gpio_out !== expected_data) begin
                $display(
                    "FAIL: Sent=%02h Received=%02h PC=%0d",
                    expected_data, gpio_out, pc
                );
                $fatal;
            end

            passed = passed + 1;

            if ((byte_value % 32) == 31)
                $display("Progress: %0d / 256 bytes passed", passed);
        end

        $display("EXHAUSTIVE UART RX TEST PASSED");
        $display("Total bytes received correctly: %0d / 256", passed);

        $finish;
    end

    initial begin
        #50000000;
        $display("FAIL: Testbench timeout");
        $fatal;
    end
endmodule
