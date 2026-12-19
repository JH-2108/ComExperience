`timescale 1ns/1ps
module xcom_data_ram_tb;
    reg clk;
    reg write_enable;
    reg [4:0] write_address;
    reg [7:0] write_data;
    reg [4:0] read_address;
    wire [7:0] read_data;
    integer errors;
    xcom_data_ram uut (
        .clk(clk),
        .write_enable(write_enable),
        .write_address(write_address),
        .write_data(write_data),
        .read_address(read_address),
        .read_data(read_data)
    );

    always #5 clk = ~clk;

    task write_memory;
        input [4:0] address;
        input [7:0] data;
        begin
            @(negedge clk);
            write_enable = 1'b1;
            write_address = address;
            write_data = data;

            @(negedge clk);
            write_enable = 1'b0;
        end
    endtask
    task check_memory;
        input [4:0] address;
        input [7:0] expected;
        begin
            read_address = address;
            #1;
            if (read_data === expected) begin
                $display(
                    "PASS: Address %0d contains %h",
                    address,
                    read_data
                );
            end
            else begin
                $display(
                    "FAIL: Address %0d expected %h, got %h",
                    address,
                    expected,
                    read_data
                );
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        write_enable = 0;
        write_address = 0;
        write_data = 0;
        read_address = 0;
        errors = 0;
        $display("XCOM DATA RAM TEST");

        write_memory(5'd0, 8'hA5);
        write_memory(5'd1, 8'h5A);
        write_memory(5'd7, 8'hFF);
        write_memory(5'd15, 8'h80);
        write_memory(5'd31, 8'h3C);

        check_memory(5'd0, 8'hA5);
        check_memory(5'd1, 8'h5A);
        check_memory(5'd7, 8'hFF);
        check_memory(5'd15, 8'h80);
        check_memory(5'd31, 8'h3C);

        check_memory(5'd2, 8'hxx);

        write_memory(5'd1, 8'hC7);
        check_memory(5'd1, 8'hC7);

        check_memory(5'd0, 8'hA5);
        check_memory(5'd7, 8'hFF);
        check_memory(5'd31, 8'h3C);

        if (errors == 0) begin
            $display("ALL DATA RAM TESTS PASSED");
        end
        else begin
            $display("DATA RAM TEST FAILED: %0d errors", errors);
        end

        $finish;
    end

endmodule
