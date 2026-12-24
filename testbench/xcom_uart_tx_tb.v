`timescale 1ns / 1ps

module xcom_uart_tx_tb;

    reg clk = 0;
    reg rst_n = 0;
    reg start = 0;
    reg prog_we = 0;
    reg [4:0] prog_addr = 0;
    reg [15:0] prog_data = 0;
    reg [7:0] gpio_in = 0;

    wire [7:0] gpio_out;
    wire [7:0] gpio_oe;
    wire busy;
    wire halted;
    wire [4:0] pc;

    integer cycles = 0;
    integer last_cycle;
    integer interval;
    integer i;
    integer address;

    reg current_level;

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

    always @(posedge clk)
        cycles = cycles + 1;

    task load_instruction;
        input [4:0] address;
        input [15:0] data;
        begin
            @(negedge clk);
            prog_we = 1;
            prog_addr = address;
            prog_data = data;

            @(negedge clk);
            prog_we = 0;
        end
    endtask

    task check_transition;
        input expected_level;
        begin
            wait (gpio_out[0] !== current_level);

            interval = cycles - last_cycle;

            if (gpio_out[0] !== expected_level) begin
                $display("ERROR: Incorrect UART bit");
                $fatal(1);
            end

            if (interval != 434) begin
                $display("ERROR: Expected 434 clocks, got %0d", interval);
                $fatal(1);
            end

            $display("UART transition: level=%b, interval=%0d clocks",
                     gpio_out[0], interval);

            current_level = expected_level;
            last_cycle = cycles;
        end
    endtask

    initial begin
        $dumpfile("xcom_uart_tx.vcd");
        $dumpvars(0, xcom_uart_tx_tb);

        repeat (3) @(negedge clk);
        rst_n = 1;

        address = 0;

        load_instruction(address, 16'h8000);
        address = address + 1;

        load_instruction(address, 16'h9000);
        address = address + 1;

        for (i = 0; i < 9; i = i + 1) begin
            load_instruction(address, 16'h50FF);
            address = address + 1;

            load_instruction(address, 16'h50B0);
            address = address + 1;

            if ((i % 2) == 0)
                load_instruction(address, 16'h8000);
            else
                load_instruction(address, 16'h9000);

            address = address + 1;
        end

        load_instruction(address, 16'hF000);

        $display("UART program loaded: 0x55, 8N1");
        $display("Expected bit interval: 434 clocks");

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        wait (gpio_out[0] === 1'b1);
        wait (gpio_out[0] === 1'b0);

        current_level = 0;
        last_cycle = cycles;

        $display("UART START BIT detected");

        check_transition(1);
        check_transition(0);
        check_transition(1);
        check_transition(0);
        check_transition(1);
        check_transition(0);
        check_transition(1);
        check_transition(0);
        check_transition(1);

        wait (halted);

        $display("--------------------------------");
        $display("XCOM SOFTWARE UART TEST PASSED");
        $display("Transmitted byte: 0x55");
        $display("Baud rate: approximately 115207");
        $display("Frame: 8N1");
        $display("--------------------------------");

        $finish;
    end

    initial begin
        #1000000;
        $display("ERROR: Simulation timeout");
        $fatal(1);
    end

endmodule
