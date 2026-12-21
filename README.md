# XCOM Quad Core programmable protocol engine 
A four engine, 16 bit programmable CPU implemented in Verilog for Tiny Tapeout and the Jane Street ASIC competition. 

XCOM is a compact, multi-engine programmable processor designed to execute user defined instruction sequences and interact with external hardware through it's GPIO pins. It features four independent CPU engines, UART based instruction loading, parallel execution, and a custom instruction set. 

Rather than implementing a fixed  hardware protocol, XCOM provides programmable execution engines that can be configured through software loaded instruction programs. 

## Features 
* Four independent 16 bit CPU engines
* Custom instruction set architecture
* UART based instruction programming
* Parallel execution across the four engines
* GPIO input and output pins
* GPIO output enable control
* Individual engine start and global start commands
* Synthesizable Verilog RTL
* Cocotb based verification
* Gate level simulation report
* Tiny Tapeout physical implementation

## Architecture 
XCOM consists of a UART programming interface connected to a quad engine processor 

UART RX -> UART Receiver -> UART programmer -> 1 of the four engines -> GPIO interface

Each engine maintains its own instruction memory and executions state.

The UART programmer writes instructions into the selected engine's instruction memory. Once programmed, the engines can execute independently or begin execution together through a global start command. 

The processor uses a custom 16 bit instruction set with operations for data movement, arithmetic, logic, GPIO interaction, branching, waiting and execution control. 

## CPU Engines 
XCOM contains four independent execution engines

|Engine|Function|
|---|---|
|Engine 0| Executes its own programmed instruction sequence|
|Engine 1| Executes its own programmed instruction sequence|
|Engine 2| Executes its own programmed instruction sequence|
|Engine 3| Executes its own programmed instruction sequence|

Each of the engine basically executes their programmed instructions

Each engine has:
* An instruction memory containing 32 instruction words
* Eight 8 bit general purpose registers
* Its own program counter
* Independent execution control
* GPIO access through the processor interface
The engines are designed to execute separate instruction programs concurrently.

## Instruction set architecture
XCOM implements a custom instruction set 
|Instruction|Description|
|---|---|
|NOP| No operation|
|LDI| Load an immediate value|
|MOV| Move data between registers|
|IN| Read an input value|
|OUT|  Write an output value|
|WAIT| Wait for an execution condition or duration|
|JMP| Unconditional jump|
|JZ| Conditional jump based on a zero condition|
|SET| Set a bit or output state|
|CLR| Clear a bit or output state|
|WAITPINT| Wait for a GPIO pin condition|
|XOR| Bitwise exclusive OR|
|ADD| Arithmetic addition|
|HALT| Stop execution|

The instruction set is designed to provide compact programmable control over GPIO and execution flow.

Exact instruction encodings and operands formats are defined by the processor RTL.

## UART Programming interface
XCOM uses an UART receiver to accept instructions and execution commands from an external controller.

The UART interface uses:
* 8 data bits
* Least significant bit first transmission
* One start bit
* One stop bit
* 115200 baud at the nominal 10 MHz clock configuration
* A programmable receiver clock divider for different system clock targets

## Programming commands
|Command| Value| Description|
|Write instruction|0x01| Write an instruction to a selected engine and memory address |
|Start engine| 0x02| Start an individual engine|
|Start all| 0x03| Start all four engines|

## Instruction Write packet
An instruction write command consists of five bytes:
|Byte| Description|
|---|---|
|0| Command (0x01)
|1| Engine number|
|2| Instruction memory address|
|3| Instruction low byte|
|4| Instruction high byte|

This interface allows instruction programs to be loaded without modifying or compiling the processor hardware. 

## GPIO Interface
XCOM provides a 32 bit internal GPIO interface 

|Signal| Function|
|---|---|
|ui[0]| UART RX|
|ui[1:7]| GPIO input bits 1 to 7|
|uo[0:7]| GPIO input bits 0 to 7|
|uio[0:7]| GPIO input / output bits 8 to 15|
|uio_oe[0:7]| GPIO output enable signals|

The remaining internal GPIO input bits are tied low in the Tiny Tapeout wrapper.

The output enable interface allows external GPIO pins to be configured for output operation. 

## Tiny tapeout implementation
XCOM is implemented using the Tiny Tapeout IHP SG13G2 / SG13CMOS5L physical design flow 

The current implementation configuration:
|Parameter| Value|
|---|---|
|Top module| tt_um_jh_2108_xcom|
|HDL| Verilog|
|Tile allocation| 3x2|
|Clock target| 25MHz|
|Clock period| 40ns|
|UART baud rate| 115200|
|CPU engines| 4|

The physical implementation has successfully completed GDS generation, gate-level testing, precheck and documentation checks for the current revision. 

## Verification
XCOM is verified using a combination of RTL simulation, Cocotb tests, and gate-level simulation

The verification process includes:
* UART instruction programming
* Instruction memory loading
* Starting all four engines
* Execution of programmed instruction sequences
* GPIO output verification
* GPIO output enable verification
* Gate level simulation using the synthesized netlist

The end to end UART test verifies that all four engines execute their programmed sequences and produce the expected GPIO output. 

## FPGA Hardware validation 
XCOM processor was successfully ported to the Icepi Zero FPGA (Lattice ECP5 LFE5U-25). 

[Icepi Zero Github Repository](https://github.com/cheyao/icepi-zero)

### Hardware Configuration 
* FPGA: Icepi Zero (LFE5U-25)
* Clock: 50MHz
* UART: 115200 baud, 8N1
* UART receiver clock divider: 434 cycles per bit
* Processor cores: 4

### Hardware test results
|Test| Expected result| Actual result| Status|
|---|---|---|---|
|FPGA heartbeat| LED blinks| LED 4 blinking| PASS|
|Individual core execution| Corresponding halted LED turns ON| Verified on all four cores| PASS|
|Four core execution| LEDs 0-3 turn ON| All four LEDs ON| PASS|
|GPIO[0] SET| HIGH (~3.3V)| 3.33V| PASS|
|GPIO[0] CLR| LOW (~0V)| 0.00V| PASS|

### GPIO Output verification
Physical voltage measurements were taken between GPIO[0] and board GND using a multimeter 
* SET GPIO[0] successfully drove the pin HIGH to 3.33V.
* CLR GPIO[0] successfully drove the pin LOW to 0V.

These tests confirm that XCOM instructions execute correctly and control a physical FPGA GPIO pin. 

## Expected test results 
The end to end UART system test verifies:
* All four engines halt after execution
* GPIO output equals 0x88442211
* GPIO output enable bits are asserted

The Tiny Tapeout gate level test checks the extremely exposed GPIO outputs and output enable signals.

## Running RTL Simulations
The project can be simulated using Icarus Verilog 
Example end to end UART system test
```text
iverilog -g2012 -s xcom_uart_system_tb -o compiled\xcom_uart_system_tb.vvp src\xcom_uart_receiver.v \xcom_uart_programmer.v src\xcom_engine.v src\xcom_quad_core.v src\xcom_uart_system.v testbench\xcom_uart_system_tb.v

vvp compiled\xcom_uart_system_tb.vvp
```
Expected output:
```text
All instructions transmitted
Sent START ALL command
PASS: All four engines halted
PASS: GPIO output = 88442211
PASS: All GPIO output enable bits asserted
XCOM: END-TO-END UART SYSTEM TEST PASSED
```
The tiny tapeout workflow also runs gate level simulation against the generated netlist

## Design goals
XCOM is a compact programmable multi engine processor architecture with a simple external programming interface.

The design aims to provide:
* A small synthesizable processor architecture
* Multiple independent execution engines
* Software defined GPIO behaviour
* Flexible instruction programming
* Parallel programmable control
* A foundation for experimenting with hardware protocol emulation

The architecture is intended to make hardware behaviour programmable through instruction sequences rather than requiring a new fixed function hardware implementation for every experiment

## Credits 


