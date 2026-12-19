`timescale 1ns / 1ps
module xcom_instruction_control_unit_tb;
    reg clk;
    reg rst_n;
    reg start;
    reg halt_instruction;
    reg wait_instruction;
    reg wait_pin_instruction;
    reg [7:0] wait_cycles;
    reg [7:0] gpio_input;
    reg [7:0] wait_pin_mask;
    reg [7:0] wait_pin_value;
    reg jump_enable;
    reg conditional_jump_enable;
    reg zero_flag;
    reg [4:0] jump_address;
    wire instruction_execute;
    wire busy;
    wire halted;
    wire wait_active;
    wire wait_pin_active;
    wire [4:0] program_counter;

    integer errors;

    xcom_instruction_control_unit dut(
        .clk(clk),
        .rst_n(rst_n),
        .start(start),

        .halt_instruction(halt_instruction),
        .wait_instruction(wait_instruction),
        .wait_pin_instruction(wait_pin_instruction),

        .wait_cycles(wait_cycles),
        .gpio_input(gpio_input),
        .wait_pin_mask(wait_pin_mask),
        .wait_pin_value(wait_pin_value),

        .jump_enable(jump_enable),
        .conditional_jump_enable(conditional_jump_enable),
        .zero_flag(zero_flag),
        .jump_address(jump_address),

        .instruction_execute(instruction_execute),
        .busy(busy),
        .halted(halted),

        .wait_active(wait_active),
        .wait_pin_active(wait_pin_active),

        .program_counter(program_counter)
    );

    always #5 clk = ~clk;

    task check;
        input [255:0] test_name;
        input condition;
        begin
            if (condition)
                $display("PASS: %0s", test_name);
            else begin
                $display("FAIL: %0s", test_name);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        rst_n = 0;
        start = 0;

        halt_instruction = 0;
        wait_instruction = 0;
        wait_pin_instruction = 0;

        wait_cycles = 0;
        gpio_input = 0;
        wait_pin_mask = 0;
        wait_pin_value = 0;

        jump_enable = 0;
        conditional_jump_enable = 0;
        zero_flag = 0;
        jump_address = 0;

        errors = 0;
        $display("XCOM INSTRUCTION CONTROL UNIT TEST");

        repeat (2) @(negedge clk);
        rst_n = 1;
        #1;

        check("PC reset to zero", program_counter == 5'd0);
        check("Initially not busy", busy == 1'b0);
        check("Initially not halted", halted == 1'b0);

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;
        #1;

        check("Engine enters busy state", busy == 1'b1);
        check("Instruction execute active", instruction_execute == 1'b1);

        @(negedge clk);
        #1;
        check("PC advances", program_counter == 5'd1);

        jump_enable = 1;
        jump_address = 5'd10;

        @(negedge clk);
        jump_enable = 0;
        #1;
        check("Unconditional jump", program_counter == 5'd10);

        conditional_jump_enable = 1;
        zero_flag = 1;
        jump_address = 5'd20;

        @(negedge clk);
        conditional_jump_enable = 0;
        #1;
        check("Conditional jump taken", program_counter == 5'd20);

        conditional_jump_enable = 1;
        zero_flag = 0;
        jump_address = 5'd25;

        @(negedge clk);
        conditional_jump_enable = 0;
        #1;
        check("Conditional jump not taken", program_counter == 5'd21);

        halt_instruction = 1;

        @(negedge clk);
        halt_instruction = 0;
        #1;

        check("Engine halted", halted == 1'b1);
        check("Engine no longer busy", busy == 1'b0);

        repeat (3) @(negedge clk);
        #1;
        $display("PC after halt and freeze cycles = %0d", program_counter);
        check("PC frozen while halted", program_counter == 5'd21);

        $display("");

        if (errors == 0)
            $display("ALL INSTRUCTION CONTROL UNIT TESTS PASSED!");
        else
            $display("INSTRUCTION CONTROL UNIT TEST FAILED: %0d errors", errors);

        $finish;
    end
endmodule
