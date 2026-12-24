`timescale 1ns / 1ps
module xcom_uart_rx_software_tb;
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

    reg [7:0] test_data [0:3];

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
        begin
            @(negedge clk);
            gpio_in[0] = bit_value;

            repeat (434)
                @(posedge clk);
        end
    endtask

    task uart_send_byte;
        input [7:0] data;
        begin
            uart_bit(1'b0);

            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1)
                uart_bit(data[bit_index]);

            uart_bit(1'b1);
        end
    endtask

    task start_receiver;
        begin
            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;

            repeat (20)
                @(posedge clk);
        end
    endtask

    task reset_receiver;
        begin
            @(negedge clk);
            rst_n = 0;
            start = 0;
            gpio_in = 8'h01;

            repeat (4)
                @(negedge clk);

            rst_n = 1;

            repeat (5)
                @(posedge clk);
        end
    endtask

    task run_uart_test;
        input [7:0] data;
        begin
            $display("Testing UART byte 0x%02h", data);

            start_receiver();
            uart_send_byte(data);

            wait (halted == 1);
            #40;

            $display("Expected: 0x%02h", data);
            $display("Received: 0x%02h", gpio_out);
            $display("Final PC: %0d", pc);

            if (gpio_out !== data) begin
                $display("FAIL: UART data mismatch");
                $fatal;
            end

            if (pc !== 5'd29) begin
                $display("FAIL: Receiver did not reach success HALT");
                $fatal;
            end

            $display("PASS: 0x%02h", data);
        end
    endtask

    initial begin
        $dumpfile("compiled/xcom_uart_rx_software.vcd");
        $dumpvars(0, xcom_uart_rx_software_tb);

        test_data[0] = 8'h00;
        test_data[1] = 8'hFF;
        test_data[2] = 8'h55;
        test_data[3] = 8'hA6;

        #40;
        rst_n = 1;

        load_instruction(0, 16'hA000);
        load_instruction(1, 16'h5289);
        load_instruction(2, 16'h3200);
        load_instruction(3, 16'hD088);

        load_instruction(4, 16'h51AF);
        load_instruction(5, 16'h3200);
        load_instruction(6, 16'hD088);

        load_instruction(7, 16'h51AF);
        load_instruction(8, 16'h3200);
        load_instruction(9, 16'hD088);

        load_instruction(10, 16'h51AF);
        load_instruction(11, 16'h3200);
        load_instruction(12, 16'hD088);

        load_instruction(13, 16'h51AF);
        load_instruction(14, 16'h3200);
        load_instruction(15, 16'hD088);

        load_instruction(16, 16'h51AF);
        load_instruction(17, 16'h3200);
        load_instruction(18, 16'hD088);

        load_instruction(19, 16'h51AF);
        load_instruction(20, 16'h3200);
        load_instruction(21, 16'hD088);

        load_instruction(22, 16'h51AF);
        load_instruction(23, 16'h3200);
        load_instruction(24, 16'hD088);

        load_instruction(25, 16'h51AF);
        load_instruction(26, 16'hE280);
        load_instruction(27, 16'h721E);
        load_instruction(28, 16'h4000);
        load_instruction(29, 16'hF000);
        load_instruction(30, 16'hF000);

        for (test_number = 0; test_number < 4; test_number = test_number + 1) begin

            if (test_number != 0)
                reset_receiver();

            run_uart_test(test_data[test_number]);
        end

        $display("ALL SOFTWARE UART RX TESTS PASSED");
        $display("4 data patterns received correctly");

        $finish;
    end

    initial begin
        #3000000;
        $display("FAIL: Testbench timeout");
        $fatal;
    end
endmodule
