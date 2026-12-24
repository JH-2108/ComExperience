`timescale 1ns / 1ps
module xcom_spi_tx_tb;
    reg clk = 0;
    reg rst_n = 0;
    reg start = 0;
    reg prog_we = 0;

    reg [4:0] prog_addr = 0;
    reg [15:0] prog_data = 0;
    reg [7:0] gpio_in = 8'h00;

    wire [7:0] gpio_out;
    wire [7:0] gpio_oe;
    wire busy;
    wire halted;
    wire [4:0] pc;

    reg [7:0] captured = 0;
    integer bit_count = 0;
    integer passed = 0;
    integer timing_errors = 0;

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

    always @(posedge gpio_out[0]) begin
        if (rst_n && gpio_oe[0] && gpio_oe[1]) begin
            if (bit_count < 8) begin
                captured[bit_count] = gpio_out[1];
                bit_count = bit_count + 1;
            end
        end
    end

    always @(gpio_out[1]) begin
        if (rst_n && gpio_oe[1] && gpio_out[0]) begin
            timing_errors = timing_errors + 1;
        end
    end

    task load_spi_program;
        begin
            load_instruction(0, 16'h1496);

            load_instruction(1, 16'hE441);
            load_instruction(2, 16'h8000);
            load_instruction(3, 16'h9000);
            load_instruction(4, 16'hD440);

            load_instruction(5, 16'hE441);
            load_instruction(6, 16'h8000);
            load_instruction(7, 16'h9000);
            load_instruction(8, 16'hD440);

            load_instruction(9, 16'hE441);
            load_instruction(10, 16'h8000);
            load_instruction(11, 16'h9000);
            load_instruction(12, 16'hD440);

            load_instruction(13, 16'hE441);
            load_instruction(14, 16'h8000);
            load_instruction(15, 16'h9000);
            load_instruction(16, 16'hD440);

            load_instruction(17, 16'hE441);
            load_instruction(18, 16'h8000);
            load_instruction(19, 16'h9000);
            load_instruction(20, 16'hD440);

            load_instruction(21, 16'hE441);
            load_instruction(22, 16'h8000);
            load_instruction(23, 16'h9000);
            load_instruction(24, 16'hD440);

            load_instruction(25, 16'hE441);
            load_instruction(26, 16'h8000);
            load_instruction(27, 16'h9000);
            load_instruction(28, 16'hD440);

            load_instruction(29, 16'hE441);
            load_instruction(30, 16'h8000);
            load_instruction(31, 16'hF000);
        end
    endtask

    initial begin
        $dumpfile("compiled/xcom_spi_tx.vcd");
        $dumpvars(0, xcom_spi_tx_tb);

        $display("XCOM SPI MODE 0 TX WAVEFORM TEST");

        #40;
        rst_n = 1;

        load_spi_program();

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        wait (halted == 1);
        #40;

        $display("Captured byte: %h", captured);
        $display("SCK rising edges: %0d", bit_count);
        $display("MOSI timing errors: %0d", timing_errors);

        if (bit_count != 8) begin
            $display("FAIL: Expected exactly 8 SCK rising edges");
            $fatal;
        end

        if (captured !== 8'h96) begin
            $display("FAIL: Expected 96, captured %h", captured);
            $fatal;
        end

        $display("PASS: Correct 8-bit LSB-first transmission");
        passed = passed + 1;

        if (timing_errors != 0) begin
            $display("FAIL: MOSI changed while SCK was HIGH");
            $fatal;
        end

        $display("PASS: MOSI remained stable during SCK HIGH");
        passed = passed + 1;

        if (gpio_oe[0] !== 1'b1 || gpio_oe[1] !== 1'b1) begin
            $display("FAIL: SCK/MOSI output enables incorrect");
            $fatal;
        end

        $display("PASS: SCK and MOSI configured as outputs");
        passed = passed + 1;

        $display("SPI TX WAVEFORM TEST PASSED");
        $display("Checks passed: %0d / 3", passed);

        $finish;
    end

    initial begin
        #1000000;
        $display("FAIL: SPI testbench timeout");
        $fatal;
    end
endmodule
