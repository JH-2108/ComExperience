`timescale 1ns/1ps
module xcom_register_file_tb;
    reg clk;
    reg rst_n;

    reg write_enable;
    reg [2:0] write_addr;
    reg [7:0] write_data;

    reg [2:0] read_addr_a;
    reg [2:0] read_addr_b;

    wire [7:0] read_data_a;
    wire [7:0] read_data_b;

    integer errors;

    xcom_register_file uut (
        .clk(clk),
        .rst_n(rst_n),

        .write_enable(write_enable),
        .write_addr(write_addr),
        .write_data(write_data),

        .read_addr_a(read_addr_a),
        .read_data_a(read_data_a),

        .read_addr_b(read_addr_b),
        .read_data_b(read_data_b)
    );
    initial clk = 0;
    always #5 clk = ~clk;
    task write_register;
        input [2:0] address;
        input [7:0] data;
        begin
            @(negedge clk);
            write_enable = 1;
            write_addr = address;
            write_data = data;

            @(negedge clk);
            write_enable = 0;
        end
    endtask
    initial begin
        rst_n = 0;
        write_enable = 0;
        write_addr = 0;
        write_data = 0;
        read_addr_a = 0;
        read_addr_b = 0;
        errors = 0;

        repeat (3) @(negedge clk);
        rst_n = 1;

        read_addr_a = 0;
        read_addr_b = 7;
        #1;
        if (read_data_a !== 8'h00 || read_data_b !== 8'h00) begin
            $display("FAIL: Register reset");
            errors = errors + 1;
        end else begin
            $display("PASS: Register reset");
        end
        write_register(0, 8'hA5);

        read_addr_a = 0;
        #1;

        if (read_data_a !== 8'hA5) begin
            $display("FAIL: R0 write/read");
            errors = errors + 1;
        end else begin
            $display("PASS: R0 write/read");
        end
        write_register(3, 8'h5A);

        read_addr_a = 0;
        read_addr_b = 3;
        #1;

        if (read_data_a !== 8'hA5 || read_data_b !== 8'h5A) begin
            $display("FAIL: Dual read ports");
            errors = errors + 1;
        end else begin
            $display("PASS: Dual read ports");
        end
        write_register(7, 8'hFF);

        read_addr_a = 7;
        #1;
        if (read_data_a !== 8'hFF) begin
            $display("FAIL: R7 write/read");
            errors = errors + 1;
        end else begin
            $display("PASS: R7 write/read");
        end
        read_addr_a = 0;
        #1;

        if (read_data_a !== 8'hA5) begin
            $display("FAIL: Register isolation");
            errors = errors + 1;
        end else begin
            $display("PASS: Register isolation");
        end

        @(negedge clk);
        rst_n = 0;

        repeat (2) @(negedge clk);

        read_addr_a = 0;
        read_addr_b = 3;
        #1;
        if (read_data_a !== 8'h00 || read_data_b !== 8'h00) begin
            $display("FAIL: Full register reset");
            errors = errors + 1;
        end else begin
            $display("PASS: Full register reset");
        end
        if (errors == 0)
            $display("XCOM REGISTER FILE TEST PASSED");
        else
            $display("XCOM REGISTER FILE TEST FAILED: %0d errors", errors);

        $finish;
    end
endmodule
