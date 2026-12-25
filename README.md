# XCOM Quad Core programmable protocol engine 
A four engine, 16-bit programmable processor implemented in Verilog for Tiny Tapeout and the Jane Street ASIC competition.

XCOM is a compact multi-engine programmable processor designed to execute user-defined instruction sequences and interact with external hardware through GPIO. It features four independent CPU engines, UART-based instruction loading, parallel execution, and a custom instruction set.

Rather than implementing a fixed-function protocol controller, XCOM provides programmable execution engines that can be configured by loading instruction programs over UART, allowing hardware behavior to be changed without redesigning the processor.

## Features 
* Four independent 16 bit programmable CPU engines 
* Custom instruction set for protocol control and GPIO operations 
* UART based instruction loading without rebuilding the hardware 
* Individual engine execution or simultaneous mutli engine launch 
* Separate instruction memory and execution state for each engine 
* Parallel GPIO output, input, and output enable control 
* SPI transmit, receive, and full-duplex functionality implemented and verified in RTL.
* Tiny Tapeout compatible Verilog implementation.
* RTL simulation, gate level functional verification, and FPGA hardware testing. 

## Architecture 
XCOM consists of a UART receiver and instruction programmer connected to four independent CPU engines. 

Each engine contains its own instruction memory, registers, program counter, and execution control. Instructions can be loaded into individual engines over UART, then executed independently or launched together. 

The engines interact with external hardware through a shared internal GPIO interface, with input, output, and output-enable signals managed by the processor architecture.

## CPU Engines 
XCOM contains four independent execution engines

|Engine|Function|
|---|---|
|Engine 0| Executes its own programmed instruction sequence|
|Engine 1| Executes its own programmed instruction sequence|
|Engine 2| Executes its own programmed instruction sequence|
|Engine 3| Executes its own programmed instruction sequence|

Each engine independently executes its own loaded instruction sequence.

Each engine has:
* An instruction memory containing 32 instruction words
* Eight 8 bit general purpose registers
* Its own program counter
* Independent execution control
* GPIO access through the processor interface
The four engines can execute separate instruction programs in parallel, enabling multiple programmable control tasks to run concurrently.

## Instruction set architecture
XCOM implements a custom instruction set for programmable control flow, data manipulation, and GPIO interaction. The following table summarizes the documented instruction mnemonics.|Instruction|Description|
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

Instruction encodings, operand layouts, and execution semantics are defined in the processor RTL.

## UART Programming interface
XCOM uses an UART receiver to accept instructions and execution commands from an external controller.

The UART programming interface uses the following serial format:
* 8 data bits
* Least significant bit first transmission
* One start bit
* One stop bit
* 115200 baud nominal operation with a clock-dependent configurable receiver divider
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
|ui_in[0]| UART RX|
|ui_in[7:1]| GPIO input bits 1 to 7|
|uo_out[7:0]| GPIO input bits 0 to 7|
|uio_in[7:0]| GPIO input bits 8 to 15|
|uio_out[7:0]|GPIO output bits 8 to 15|
|uio_oe[7:0]|Output enable signals for GPIO bits 8 to 15| 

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

The current revision has successfully completed GDS generation, gate-level functional testing, physical-design checks, and TinyTapeout precheck and documentation validation. 

## Verification

XCOM has been verified through RTL simulation, gate-level functional testing, and FPGA hardware validation.

The verification suite covers:

- Instruction execution and program control flow
- UART instruction programming and memory loading
- UART timing tolerance and invalid-frame recovery
- Exhaustive testing of all 256 UART byte values
- Randomized UART streams and continuous reception
- Execution of all four engines
- GPIO output and output-enable behavior
- SPI transmission, reception, and full-duplex operation

The design also completed the TinyTapeout physical-design flow, including GDS generation, DRC, LVS, and timing checks.

Simulation and physical-design verification validate the digital implementation and layout flow; they do not constitute testing on fabricated ASIC silicon. 

## FPGA Hardware validation 

XCOM was deployed and tested on an Icepi Zero FPGA board using an ECP5 LFE5U-25 FPGA.

Hardware tests included LED output control, execution across the four CPU engines, and GPIO voltage validation. GPIO output behavior was verified on the physical FPGA board, demonstrating that the processor can execute programmed instructions and control external signals.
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
|Indiviaul engine execution|Corresponding engine indicator activates| Verified on all four engines| PASS|
|Four engine execution| Engine indicators 0 to 3 activate| All four LEDs on| PASS|
|GPIO[0] SET| HIGH (~3.3V)| 3.33V| PASS|
|GPIO[0] CLR| LOW(~0V)| 0V| PASS|

### GPIO Output verification
Physical voltage measurements were taken between GPIO[0] and board GND using a multimeter 
* SET GPIO[0] successfully drove the pin HIGH to 3.33V.
* CLR GPIO[0] successfully drove the pin LOW to 0V.

These tests confirm that XCOM instructions execute correctly and control a physical FPGA GPIO pin. 

## Expected test results 
The end to end UART system test verifies:
* All four engines complete their programmed sequences and halt
* The internal 32 bit GPIO output matches the expected value 0x88442211
* The GPIO output enable signals match the expected configuration

The Tiny Tapeout gate level test separately verifies the externally exposed GPIO output and output enable signals through the generated netlist. 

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

XCOM aims to make hardware control behavior programmable through instruction sequences, reducing the need to design a new fixed-function hardware controller for every protocol or experiment.
