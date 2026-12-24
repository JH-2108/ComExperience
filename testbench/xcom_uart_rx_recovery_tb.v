`timescale 1ns / 1ps
module xcom_uart_rx_recovery_tb;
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
    integer passed;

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

    task uart_send_bad_stop;
        input [7:0] data;
        input integer duration;
        begin
            uart_bit(1'b0, duration);

            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1)
                uart_bit(data[bit_index], duration);

            uart_bit(1'b0, duration);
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

    task load_receiver_program;
        begin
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

            load_instruction(30, 16'hA100); 
            load_instruction(31, 16'h6000); 
        end
    endtask

    initial begin
        $dumpfile("compiled/xcom_uart_rx_recovery.vcd");
        $dumpvars(0, xcom_uart_rx_recovery_tb);

        passed = 0;

        #40;
        rst_n = 1;

        load_receiver_program();

        $display("XCOM UART RX AUTONOMOUS RECOVERY TEST");

        reset_receiver();
        start_receiver();

        $display("TEST 1: Malformed frame triggers recovery path");

        uart_send_bad_stop(8'hA6, 434);

        wait (pc == 5'd30);
        #40;

        if (halted) begin
            $display("FAIL: Processor halted after framing error");
            $fatal;
        end

        if (pc !== 5'd30) begin
            $display("FAIL: Recovery PC incorrect: %0d", pc);
            $fatal;
        end

        $display("PASS: Framing error branches to recovery code at PC 30");
        passed = passed + 1;

        $display("TEST 2: Receiver waits for idle HIGH and resumes");

        uart_bit(1'b1, 434);

        uart_send_byte(8'h5A, 434);

        wait (gpio_out === 8'h5A);
        #40;

        if (halted) begin
            $display("FAIL: Processor halted after recovery");
            $fatal;
        end

        $display("PASS: Recovered and received 5A without reset");
        passed = passed + 1;

        $display("TEST 3: Reception continues after recovery");

        uart_send_byte(8'hC3, 434);

        wait (gpio_out === 8'hC3);
        #40;

        if (halted) begin
            $display("FAIL: Processor halted during continued reception");
            $fatal;
        end

        $display("PASS: Received C3 after recovered 5A");
        passed = passed + 1;

        $display("TEST 4: Repeated framing-error recovery");

        uart_send_bad_stop(8'h19, 434);

        wait (pc == 5'd30);
        #40;

        if (halted) begin
            $display("FAIL: Processor halted on second framing error");
            $fatal;
        end

        uart_bit(1'b1, 434);

        uart_send_byte(8'hA5, 434);

        wait (gpio_out === 8'hA5);
        #40;

        if (halted) begin
            $display("FAIL: Processor halted after second recovery");
            $fatal;
        end

        $display("PASS: Recovered again and received A5 without reset");
        passed = passed + 1;

        $display("AUTONOMOUS RECOVERY TEST PASSED");
        $display("Checks passed: %0d / 4", passed);

        $finish;
    end

    initial begin
        #5000000;
        $display("FAIL: Testbench timeout");
        $fatal;
    end
endmodule
