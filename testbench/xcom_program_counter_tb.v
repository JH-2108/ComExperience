
`timescale 1ns/1ps

module xcom_program_counter_tb;

    reg clk;
    reg rst_n;

    reg enable;
    reg stall;
    reg halt;
    reg jump_enable;
    reg conditional_jump_enable;
    reg zero_flag;
    reg [4:0] jump_address;
    wire [4:0] program_counter;
    integer errors;

    xcom_program_counter uut (
        .clk(clk),
        .rst_n(rst_n),

        .enable(enable),
        .stall(stall),
        .halt(halt),

        .jump_enable(jump_enable),
        .conditional_jump_enable(conditional_jump_enable),
        .zero_flag(zero_flag),

        .jump_address(jump_address),

        .program_counter(program_counter)
    );

    always #5 clk = ~clk;

    task tick;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    task check_pc;
        input [4:0] expected;
        input [255:0] test_name;
        begin
            if (program_counter === expected) begin
                $display("PASS: %0s", test_name);
            end
            else begin
                $display(
                    "FAIL: %0s expected PC=%0d got PC=%0d",
                    test_name,
                    expected,
                    program_counter
                );
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        rst_n = 0;

        enable = 0;
        stall = 0;
        halt = 0;

        jump_enable = 0;
        conditional_jump_enable = 0;
        zero_flag = 0;

        jump_address = 0;
        errors = 0;

        $display("XCOM PROGRAM COUNTER TEST");

        tick();
        check_pc(5'd0, "Reset sets PC to zero");

        rst_n = 1;

        enable = 1;
        tick();
        check_pc(5'd1, "Sequential increment");

        tick();
        check_pc(5'd2, "Second increment");

        stall = 1;
        tick();
        check_pc(5'd2, "Stall holds PC");

        stall = 0;

        jump_enable = 1;
        jump_address = 5'd12;
        tick();
        check_pc(5'd12, "Unconditional jump");

        jump_enable = 0;

        conditional_jump_enable = 1;
        zero_flag = 0;
        jump_address = 5'd20;
        tick();
        check_pc(5'd13, "Conditional jump not taken");

        zero_flag = 1;
        tick();
        check_pc(5'd20, "Conditional jump taken");

        conditional_jump_enable = 0;

        halt = 1;
        tick();
        check_pc(5'd20, "HALT holds PC");

        halt = 0;

        enable = 0;
        tick();
        check_pc(5'd20, "Disabled PC holds");

        enable = 1;
        tick();
        check_pc(5'd21, "PC resumes incrementing");

        jump_enable = 1;
        jump_address = 5'd31;
        tick();
        check_pc(5'd31, "Jump to final address");

        jump_enable = 0;
        tick();
        check_pc(5'd0, "PC wraps from 31 to 0");

        if (errors == 0)
            $display("ALL PROGRAM COUNTER TESTS PASSED");
        else
            $display("PROGRAM COUNTER TEST FAILED: %0d errors", errors);

        $finish;
    end
endmodule
