`timescale 1ns / 1ps
module xcom_uart_rx_random_tb;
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
    integer test_number;
    integer passed;
    integer random_seed;
    integer random_gap;
    integer random_period;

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

    task idle_gap;
        input integer duration;
        begin
            @(negedge clk);
            gpio_in[0] = 1'b1;

            repeat (duration)
                @(posedge clk);
        end
    endtask

    initial begin
        $dumpfile("compiled/xcom_uart_rx_random.vcd");
        $dumpvars(0, xcom_uart_rx_random_tb);

        passed = 0;
        random_seed = 32'h2108C0DE;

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

        $display("XCOM UART RX RANDOMIZED STREAM TEST");
        $display("Frames: 100");
        $display("Bit period: randomized 420-448 clocks per frame");
        $display("Idle gap range: 0-1000 clocks");

        for (test_number = 0; test_number < 100; test_number = test_number + 1) begin

            random_gap = ($random(random_seed) & 32'h7FFFFFFF) % 1001;
            random_period = 420 + (($random(random_seed) & 32'h7FFFFFFF) % 29);
            expected_data = $random(random_seed);
    
            idle_gap(random_gap);

            uart_send_byte(expected_data, random_period);

            repeat (500)
                @(posedge clk);

            if (gpio_oe !== 8'hFF) begin
                $display(
                    "FAIL: GPIO output enable missing at frame %0d",
                    test_number
                );
                $fatal;
            end

            if (gpio_out !== expected_data) begin
                $display(
                    "FAIL: frame=%0d sent=%02h received=%02h gap=%0d",
                    test_number,
                    expected_data,
                    gpio_out,
                    random_gap
                );
                $fatal;
            end

            passed = passed + 1;
            if ((passed % 10) == 0)
                $display("Progress: %0d / 100 frames passed", passed);
        end

        $display("RANDOMIZED UART STREAM TEST PASSED");
        $display("Total frames received correctly: %0d / 100", passed);

        $finish;
    end

    initial begin
        #50000000;
        $display("FAIL: Testbench timeout");
        $fatal;
    end
endmodule