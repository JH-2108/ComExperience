`timescale 1ns / 1ps

module xcom_control_unit_tb;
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

    wire instruction_execute;
    wire pc_enable;
    wire pc_stall;

    wire busy;
    wire halted;

    wire wait_active;
    wire wait_pin_active;

    integer errors;

    xcom_control_unit uut (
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
        
        .instruction_execute(instruction_execute),
        .pc_enable(pc_enable),
        .pc_stall(pc_stall),

        .busy(busy),
        .halted(halted),

        .wait_active(wait_active),
        .wait_pin_active(wait_pin_active)
    );

    always #5 clk = ~clk;

    task tick;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    task check;
        input condition;
        input [255:0] test_name;
        begin
            if (condition) begin 
                $display("PASS: %0s", test_name);
            end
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

        errors = 0; 

        $display("XCOM CONTROL UNIT TEST");

        tick();
        check(!busy && !halted, "Reset enters IDLE");

        rst_n = 1;

        start = 1;
        tick();
        start = 0; 

        #1;
        check(instruction_execute && pc_enable && busy, "Start enters EXECUTE");

        wait_instruction = 1;
        wait_cycles = 8'd3;

        tick();

        wait_instruction = 0;

        #1;
        check(wait_active && pc_stall && busy, "WAIT enters wait state");

        tick();
        check(wait_active, "WAIT countdown cycle 1");

        tick();
        check(wait_active, "WAIT countdown cycle 2");

        tick();
        check(instruction_execute && pc_enable, "WAIT returns to EXECUTE");

        wait_pin_instruction = 1;
        wait_pin_mask = 8'h01;
        wait_pin_value = 8'h01;

        tick();

        wait_pin_instruction = 0; 
        #1;
        check(wait_pin_active && pc_stall, "WAIT_PIN enters wait state");

        gpio_input = 8'h00;
        tick();
        check(wait_pin_active, "WAIT_PIN remains waiting");

        gpio_input = 8'h01;
        tick();
        check(instruction_execute && pc_enable, "WAIT_PIN resumes execution");

        halt_instruction = 1;
        tick();

        halt_instruction = 0; 

        #1;
        check(halted && !busy, "HALT enters halted state");

        start = 1;
        tick();
        start = 0; 

        #1;
        check(halted, "HALTED state remains latched");

        if (errors == 0)
            $display("ALL CONTROL UNIT TESTS PASSED!");
        else
            $display("CONTROL UNIT TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
