# XCOM software UART receiver verification
## Overview 
This document describes the implementation and simulation verification of a software defined UART receiver running on the XCOM custom processor 

The receiver demonstrates that the XCOM chip can execute a serial communication protocol using its own instruction set and GPIO interface rather than relying on a dedicated hardware UART receiver for the decoding process. 

The project uses Verilog RTL and Icarus Verilog simulation to validate processor instructions, GPIOO behaviour, UART reception, timing variation, framing error detection, and repeated frame processing. 

The receiver is currently verified in simulation. Physical hardware validation of this software UART implementation remains future work. 

## Processor architecture 
The UART receiver executes on the compact XCOM processor implemented in: 

src/xcom_engine.v

The processor includes:
* 32 words of 16 bit program memory 
* Eight 8 bit general purpose registers 
* 8 bit GPIO input 
* 8 bit GPIO output 
* 8 bit GPIO output-enable control 
* 5 bit program counter 
* Busy and halted execution state 
* Programmable instruction execution
* Conditional and unconditional branching 
* GPIO bit level input and output instructions 

The processor is mainly designed to execute small programs that directly manipulate GPIO signals and perfrom protocol related operations. 

The UART receiver is a program stored in XCOM instruction memory. Its behavior is determined by the instruction sequence rather than a dedicated UART RX state machine. 

## Instruction set features used 
The software receiver uses the following XCOM instructions: 
|Opcode| Instruction| Purpose|
|---|---|---|
|0x2| MOV | Register transfer|
|0x3| IN| Read GPIO input|
|0x4| OUT| Read GPIO output|
|0x5| WAIT| delay instruction execution|
|0x6| JMP| unconditional branch|
|0x7| JZ| conditional branch|
|0xA| WAITPIN| wait for a selected GPIO level|
|0XD| SHRIN| Shift a sampled bit into a register|
|0xE| INBIT| Read an individual GPIO bit|
The receiver relies on WAIT and WAITPIN for timing and synchronization, IN for sampling GPIO, SHRIN for assembling the received byte, and INBIT plus JZ for stop bit checking. 

## UART frame format 
The receiver is tested using an 8N1 UART frame format. 
Each frame consists of:
* One LOW start bit
* Eight data bits 
* Least significant bit transmitted first
* One HIGH stop bit 

The testbench drive the UART signal through GPIO input bit 0.

The nominal simulated bit period is 434 processor clock cycles.

The timing variation tests use bit periods from 420 to 448 clock cycles. 

## Software receiver operation
The receiver operates through the following instruction level process:
1. Wait for the GPIO input to transition to LOW start bit level.
2. Wait toward  the center of the first data bit.
3. Sample GPIO input 
4. Shift the sampled value into the receive register.
5. Repeat the delay and sample process for the remaining data bits.
6. Sample the stop bit
7. Detect and invalid LOW stop bit through conditional branching.
8. Output the received byte through GPIO
9. Return to the beginning of the receive program for subsequent frames.

This implementation demonstrates protocol reception through processor instructions and GPIO operations

## Verification environment 
The verification environment uses:
* Verilog RTL 
* Icarus Verilog compiler 
* Icarus Verilog simulation runtime 
* Custom Verilog testbenches
* Waveform generation using VCD files 

The testbenches instantiate the XCOM engine directly, load the receiver program into instruction memory, drive serial input waveforms, and compare the processor's output against expected values. 

The primary RTL under test is: 

**src/xcom_engine.v**

All tests described here are simulation based **only**. 

## ISA regression verification
Testbench:

**testbench/xcom_engine_isa_tb.v**

The instruction extension regression test verifies:
* AND
* SHL
* SHR
* SHRIN
* OUTBIT 
* INBIT 
* Extended WAIT timing 

Result: 
**XCOM ISA EXTENSION TEST PASSED**

The testbench reported that the supported instruction operations were verified and that GPIO output and output enable valeus were correct.

This regression test ensures the processor instruction extensions required by the software UART receiver continue to operate

## Basic software UART reception
Testbench:
**testbench/xcom_uart_rx_software_tb.v**

The basic receiver test verifies that XCOM can decode externally driven UART frames and return the received byte through GPIO output.

The test includes the following patterns:
|Data| Description|
|---|---|
|0x00|All data bits LOW|
|0xFF| All data bits HIGH|
|0x55|Alternating data bits|
|0xA6|Mixxed data pattern|

Result:
**ALL SOFTWARE UART RX TESTS PASSED**

All four patterns were decoded correctly.

## UART timing tolerance verification
Testbench:
**testbench/xcom_uart_rx_tolerance_tb.v**

The receiver was testeed using three UART bit periods. 
|Bit period| Approximated baud rate| Frames tested|
|---|---|---|
|420 clocks| 119048 baud| 4|
|434 clocks| 115207 baud| 4|
|448 clocks| 111607 baud| 4|

Each bit period was tested with four data patterns:
* 0x00
* 0xFF
* 0x55
* 0xA6

Result:
**TIMING TOLERANCE TEST PASSED**

Total frame received correctly:
12/12

This establishes successful reception across the tested bit period range under ideal simulated digital input conditions. 

It does not establish an exhaustic UART clock tolerance specification

## Framing error and continuous reception verification

Testbench:
**testbench/xcom_uart_rx_robustness_tb.v**

This testbench checks three receiver behaviours. 
### Invalid stop bit 
A frame with a LOW stop bit was transmitted.

The receiver detected the framing error and branched to the error halt instruction ad PC 30. 

Result:
**PASS: Invalid stop bit detected at PC30**

### Back to back frames
Two valid frames were sent in sequence:
* 0x3C
* 0xC3

Both were received correctly. 
Result: 
**PASS: First frame received: 3C**
**PASS: Second frame received: C3**

### Continuous reception
A third valid frame was transmitted:
* 0x96
The receiver decoded the byte and remained active. 

Result:
**PASS: Third frame received: 96**
Overall:
**ROBUSTNESS TEST PASSED**
Checks pased:
3/3

## Exhaustive byte verification
Testbench:
**testbench/xcom_uart_rx_all_bytes_tb.v**

The exhaustic byte test transmits every possible 8 bit data value 

The test sequence covers:
0x00 through 0xFF

Each received byte is compared against the expected value.
The receiver is configured to return to its receive loop after successful reception. 

Result:
**EXHAUSTIVE UART RX TEST PASSED**

Total bytes received correctly:
256/256

This test provides exhaustive coverage of the possible 8 bit UART data values at the tested nominal timing.

It does not cover all possible frame timing, electrical noise, or phhysical interface conditions. 

## Randomized UART stream verification
Testbench:
**testbench/xcom_uart_rx_random_tb.v**

The randomized stream test verifies reception under less predictable data and timing conditions. 

Test parameters:
* 100 UART frames 
* Pseudo random byte values 
* Fixed random seed: 32'h2108C0DE
* Bit period independently randomized for each frame 
* Bit period range: 420 to 448 processor clock cycles
* Random idle gaps between frames 
* Idle gap range: 0 to 1000 processor clock cycles 

Every received byte is compared with its expected vaue. 

Result:
**RANDOMIZED UART STREAM TEST PASSED**

Total frames received correctly: 
100/100

The fixed random seed makes the test sequence reproducible. 

This test verifies the receiver against the generated randomized traffic sequence. It is not a formal proof of correctness for every possible UART sequence or timing combination. 

## Verification summary 
|verification| result|
|---|---|
|ISA extension regression| PASS|
|Basic software UART reception| 4/4|
|Timing variation| 12/12|
|Invalid stop bit detection| PASS|
|Back to back reception| PASS|
|Continuous reception| 3 frames|
|Exchaustive 8 bit byte reception | 256/256|
|Randomized UART stream| 100/100|
All listed simulatinot ests completed successfully 

## Reproducibility 
The tests can be compiled and run using Icarus Verilog from the project root directory 

**ISA regression**
```text
iverilog -g2012 -o compiled/xcom_engine_isa_tb.vvp/src/xcom_engine.v testbench/xcom_engine_isa_tb.v
vvp compiled/xcom_engine_isa_tb.vvp
```

**Basic UART RX**
```text
iverilog -g2012 -o compiled/xcom_uart_rx_software_tb.vvp src/xcom_engine.v testbench/xcom_uart_rx_software_tb.v
vvp compiled/xcom_uart_rx_software_tb.vvp
```

**Timing tolerance**
```text
iverilog -g2012 -o compiled/xcom_uart_rx_tolerance_tb.vvp src/xcom_engine.v testbench/xcom_uart_rx_tolerance_tb.v
vvp compiled/xcom_uart_rx_tolerance_tb.vvp
```
**Robustness**
```text
iverilog -g2012 -o compiled/xcom_uart_rx_robustness_tb.vvp src/xcom_engine.v testbench/xcom_uart_rx_robustness_tb.v
vvp compiled/xcom_uart_rx_robustness_tb.vvp
```

**Exhaustive byte test**
```text 
iverilog -g2012 -o compiled/xcom_uart_rx_all_bytes_tb.vvp src/xcom_engine.v testbench/xcom_uart_rx_all_bytes_tb.v
vvp compiled/xcom_uart_rx_all_bytes_tb.vvp
```

**Randomized stream test**
```text 
iverilog -g2012 -o compiled/xcom_uart_rx_random_tb.vvp src/xcom_engine.v testbench/xcom_uart_rx_random_tb.v
vvp compiled/xcom_uart_rx_random_tb.vvp
```

## Limitations and future work 
The following areas remain future work:
* Physical FGA or ASIC validation of the software receiver 
* Electrical noise and signal integrity testing
* More extensive jitter and timing boundary tests
* Additional malformed frame tests
* Receiver recovery after framing errors
* Verification across different processor clock frequencies 
* Independent reference model checking 
* Additional software defined protocols such as SPI 
* Synthesis and ASIC implementation checks for the complete processor 

These limittions are acknowledged to distinguish verified functionality from planned future capabilities. 

## Conclusion
The XCOM softwaare UART receiver demonstrates that a custom instruction set processor can implement serial communication reception through instruction execution and GPIO 

The verification results include:
* Successful decoding of all 256 possible byte values 
* Successful reception of randomized data streams
* Successful operation across the tested bit period variation.
* Detection of an invalid stop bit 
* Successful sequential and continuous frame reception

The results support the feasibility of software defined protocol handling on XCOM and provide  reproducible simulations foundatino for further protocol implementation and ASIC verification. 