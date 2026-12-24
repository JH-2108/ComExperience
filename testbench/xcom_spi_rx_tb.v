`timescale 1ns / 1ps
module xcom_spi_rx_tb;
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
    integer checks = 0;
    integer i;
    reg [7:0] tx_byte = 8'hA6;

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

    always @(posedge clk) begin
        if (busy)
            $display("TRACE pc=%0d instr=%04h gpio=%02h R0=%02h R1=%02h",
                    pc, dut.program_mem[pc], gpio_in,
                    dut.regs[0], dut.regs[1]);
        else if (start)
            $display("TRACE start pulse");
        else if (halted)
            $display("TRACE halted at pc=%0d", pc);
    end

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

    task send_bit;
        input bit_value;
        begin
            @(negedge clk);
            gpio_in = {6'b0, bit_value, 1'b0};

            repeat (5) @(negedge clk);

            gpio_in = {6'b0, bit_value, 1'b1};

            repeat (5) @(negedge clk);

            gpio_in = {6'b0, bit_value, 1'b0};

            repeat (5) @(negedge clk);
        end
    endtask

    initial begin
        $dumpfile("compiled/xcom_spi_rx.vcd");
        $dumpvars(0, xcom_spi_rx_tb);

        $display("XCOM SPI MODE 0 8-BIT RX TEST");

        load_instruction( 0, 16'hA100);
        load_instruction( 1, 16'hE281);
        load_instruction( 2, 16'hD088);
        load_instruction( 3, 16'hA000);

        load_instruction( 4, 16'hA100);
        load_instruction( 5, 16'hE281);
        load_instruction( 6, 16'hD088);
        load_instruction( 7, 16'hA000);

        load_instruction( 8, 16'hA100);
        load_instruction( 9, 16'hE281);
        load_instruction(10, 16'hD088);
        load_instruction(11, 16'hA000);

        load_instruction(12, 16'hA100);
        load_instruction(13, 16'hE281);
        load_instruction(14, 16'hD088);
        load_instruction(15, 16'hA000);

        load_instruction(16, 16'hA100);
        load_instruction(17, 16'hE281);
        load_instruction(18, 16'hD088);
        load_instruction(19, 16'hA000);

        load_instruction(20, 16'hA100);
        load_instruction(21, 16'hE281);
        load_instruction(22, 16'hD088);
        load_instruction(23, 16'hA000);

        load_instruction(24, 16'hA100);
        load_instruction(25, 16'hE281);
        load_instruction(26, 16'hD088);
        load_instruction(27, 16'hA000);

        load_instruction(28, 16'hA100);
        load_instruction(29, 16'hE281);
        load_instruction(30, 16'hD088);
        load_instruction(31, 16'hF000);

        @(negedge clk);
        rst_n = 0;
        gpio_in = 0;

        repeat (4) @(negedge clk);

        rst_n = 1;

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        wait (busy == 1'b1);
        wait (pc == 5'd0);

        @(negedge clk);
        @(negedge clk);

        for (i = 0; i < 8; i = i + 1)
            send_bit(tx_byte[i]);

        wait (halted == 1);

        repeat (3) @(negedge clk);

        $display("Transmitted byte: %02h", tx_byte);
        $display("Received byte in R0: %02h", dut.regs[0]);

        if (dut.regs[0] === 8'hA6) begin
            $display("PASS: SPI RX reconstructed 0xA6 correctly");
            checks = checks + 1;
        end
        else begin
            $display("FAIL: Expected A6, got %02h", dut.regs[0]);
        end

        if (halted === 1'b1) begin
            $display("PASS: Receiver completed 8 bits and halted");
            checks = checks + 1;
        end
        else begin
            $display("FAIL: Receiver did not halt");
        end

        if (checks == 2)
            $display("SPI 8-BIT RX TEST PASSED");
        else begin
            $display("SPI 8-BIT RX TEST FAILED");
            $fatal(1, "SPI RX test failed: %0d / 2 checks passed", checks);
        end

        $display("Checks passed: %0d / 2", checks);

        $finish;
    end

    initial begin
        #100000;
        $display("TIMEOUT: SPI RX test did not finish");
        $fatal(1, "SPI RX test timed out");
    end
endmodule