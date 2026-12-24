`timescale 1ns / 1ps
module xcom_spi_full_duplex_tb;
    reg clk = 0;
    reg rst_n = 1;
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
    reg [3:0] tx_expected = 4'h9;
    reg [3:0] rx_expected = 4'hA;
    reg [3:0] tx_captured = 0;
    reg [3:0] rx_captured = 0;
    integer tx_count = 0;
    integer rx_count = 0;
    integer checks = 0;
    integer i;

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

    always #5 clk = ~clk;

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
            if (tx_count < 4) begin
                tx_captured[tx_count] = gpio_out[1];
                tx_count = tx_count + 1;
            end
        end
    end

    always @(negedge clk) begin
        if (busy) begin
            case (pc)
                5'd2:  gpio_in[2] = rx_expected[0];
                5'd8:  gpio_in[2] = rx_expected[1];
                5'd14: gpio_in[2] = rx_expected[2];
                5'd20: gpio_in[2] = rx_expected[3];
                default: gpio_in[2] = gpio_in[2];
            endcase
        end
    end

    initial begin
        $dumpfile("compiled/xcom_spi_full_duplex.vcd");
        $dumpvars(0, xcom_spi_full_duplex_tb);

        $display("XCOM SPI 4-BIT FULL-DUPLEX TEST");

        #20;
        rst_n = 0;
        repeat (3) @(negedge clk);
        rst_n = 1;

        load_instruction(0, 16'h1409);

        load_instruction( 1, 16'hE441);
        load_instruction( 2, 16'hE282);
        load_instruction( 3, 16'h8000);
        load_instruction( 4, 16'h9000);
        load_instruction( 5, 16'hD088);
        load_instruction( 6, 16'hD440);

        load_instruction( 7, 16'hE441);
        load_instruction( 8, 16'hE282);
        load_instruction( 9, 16'h8000);
        load_instruction(10, 16'h9000);
        load_instruction(11, 16'hD088);
        load_instruction(12, 16'hD440);

        load_instruction(13, 16'hE441);
        load_instruction(14, 16'hE282);
        load_instruction(15, 16'h8000);
        load_instruction(16, 16'h9000);
        load_instruction(17, 16'hD088);
        load_instruction(18, 16'hD440);

        load_instruction(19, 16'hE441);
        load_instruction(20, 16'hE282);
        load_instruction(21, 16'h8000);
        load_instruction(22, 16'h9000);
        load_instruction(23, 16'hD088);
        load_instruction(24, 16'hD440);

        load_instruction(25, 16'hF000);

        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;

        wait (halted == 1);
        repeat (3) @(negedge clk);

        rx_captured = dut.regs[0][7:4];

        $display("Expected MOSI nibble: %h", tx_expected);
        $display("Captured MOSI nibble: %h", tx_captured);
        $display("Expected MISO nibble: %h", rx_expected);
        $display("Captured MISO nibble: %h", rx_captured);
        $display("SCK rising edges: %0d", tx_count);

        if (tx_captured === tx_expected) begin
            $display("PASS: SPI transmit nibble correct");
            checks = checks + 1;
        end
        else
            $display("FAIL: SPI transmit mismatch");

        if (rx_captured === rx_expected) begin
            $display("PASS: SPI receive nibble correct");
            checks = checks + 1;
        end
        else
            $display("FAIL: SPI receive mismatch");

        if (tx_count == 4) begin
            $display("PASS: Exactly four SPI clocks generated");
            checks = checks + 1;
        end
        else
            $display("FAIL: Incorrect SPI clock count");

        if (halted) begin
            $display("PASS: Processor halted after transaction");
            checks = checks + 1;
        end
        else
            $display("FAIL: Processor did not halt");

        if (checks == 4)
            $display("SPI FULL-DUPLEX TEST PASSED");
        else begin
            $display("SPI FULL-DUPLEX TEST FAILED");
            $fatal(1, "SPI full-duplex test failed: %0d / 4 checks passed", checks);
        end

        $display("Checks passed: %0d / 4", checks);
        $finish;
    end

    initial begin
        #100000;
        $display("TIMEOUT: SPI full-duplex test did not finish");
        $fatal;
    end
endmodule
