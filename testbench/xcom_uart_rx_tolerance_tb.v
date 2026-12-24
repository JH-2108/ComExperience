`timescale 1ns / 1ps
module xcom_uart_rx_tolerance_tb;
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
    integer period_index;
    integer passed;

    reg [7:0] test_data [0:3];
    integer bit_periods [0:2];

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

    task run_test;
        input [7:0] data;
        input integer duration;
        begin
            reset_receiver();

            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;

            repeat (20)
                @(posedge clk);

            uart_send_byte(data, duration);

            wait (halted == 1);
            #40;

            if (gpio_out !== data || pc !== 5'd29) begin
                $display(
                    "FAIL: data=%02h period=%0d received=%02h pc=%0d",
                    data, duration, gpio_out, pc
                );
                $fatal;
            end

            $display(
                "PASS: data=%02h period=%0d received=%02h",
                data, duration, gpio_out
            );

            passed = passed + 1;
        end
    endtask

    initial begin
        $dumpfile("compiled/xcom_uart_rx_tolerance.vcd");
        $dumpvars(0, xcom_uart_rx_tolerance_tb);
        test_data[0] = 8'h00;
        test_data[1] = 8'hFF;
        test_data[2] = 8'h55;
        test_data[3] = 8'hA6;

        bit_periods[0] = 420;
        bit_periods[1] = 434;
        bit_periods[2] = 448;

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
        load_instruction(29, 16'hF000);
        load_instruction(30, 16'hF000);

        $display("XCOM UART RX TIMING TOLERANCE");

        for (period_index = 0; period_index < 3; period_index = period_index + 1) begin
            $display("");
            $display("Testing bit period %0d clocks", bit_periods[period_index]);

            for (test_number = 0; test_number < 4; test_number = test_number + 1) begin
                run_test(
                    test_data[test_number],
                    bit_periods[period_index]
                );
            end
        end

        $display("TIMING TOLERANCE TEST PASSED");
        $display("Total frames passed: %0d / 12", passed);

        $finish;
    end

    initial begin
        #5000000;
        $display("FAIL: Testbench timeout");
        $fatal;
    end
endmodule
