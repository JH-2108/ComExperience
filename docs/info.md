# XCOM 
XCOM is a four engine, 16 bit programmable CPU designed in Verilog. It features a UART based instruction programming interface, parallel execution across four independent CPU engines, and GPIO input / output capabilities.

## How it works
XCOM contains four independent CPU engines that would execute theri own instruction programs.

Each engine has its own instruction memory and register state. The UART receiver accepts serial data from an external controller and passes commands to the UART programmer. 

The programmer supports writing instructions into individual engine memories and starting one engine or all four engines at the same time. 

Each CPU engine executes a compact instruction set that includes operations for loading values, moving data, arithmetic, local operations, GPIO input / output, conditional branching and halting.

The four engines share the external GPIO interface, allowing their programs to perform parallel operations.

The design operates from the Tiny Tapeout clock and uses the active low reset and enable signals to control the system.

## How to test it 
The project includes a Cocotb testbench for RTL and gate level simulation

The testbench verifies the UART programming interface by transmitting instruction packes to XCOM, programming the four CPU engines, and issuing the start all command.

The test checks the expected GPIO output values and output enable signals to verify that the programmed CPU engines execute correctly.

The test can be run through the Tiny Tapeout Github actions workflow, which builds the entire design and runs the gate-level simulation using the generated netlist. 

## Pinout
* ui[0]: UART RX programming interface
* ut[1:7]: GPIO input bits 1 to 7 
* uo[0:7]: GPIO output bits 0 to 7
* uio[0:7]: GPIO input / output bits 8 to 15

The GPIO input bus is 31 bits wide internally, but only bits 1 to 15 are externally connected to input pins. The remaining input bits are tied low.

The GPIO output bus is 32 bits wide internally, but only the lowest 16 bits are mapped to external pins.

## UART programming protocol
XCOM accepts UART commands using 8 bit data, least significant bit first, with a start bit and a stop bit.

Supported commands:
* 0x01: Write an instruction to a selected engine and instruction address.
* 0x02: Start an individual engine
* 0x03: Start all four engines

## Features
* Four independent 16 bit CPU engines
* UART instruction programming
* Parallel execution
* GPIO input and output 
* GPIO output enable control 
* Compact custom instructions et 
* Verilog RTL and gate level simulation support