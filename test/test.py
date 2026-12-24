import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer, ClockCycles

UART_BIT_TIME_NS = 8680


async def uart_send_bit(dut, bit):
    dut.ui_in.value = bit
    await Timer(UART_BIT_TIME_NS, unit="ns")


async def uart_send_byte(dut, value):
    await uart_send_bit(dut, 0)

    for i in range(8):
        await uart_send_bit(dut, (value >> i) & 1)

    await uart_send_bit(dut, 1)


async def uart_send_packet(dut, packet):
    for byte in packet:
        await uart_send_byte(dut, byte)


@cocotb.test()
async def test_xcom_uart_quad_core(dut):

    dut._log.info("XCOM GATE LEVEL TEST START")

    cocotb.start_soon(
        Clock(dut.clk, 40, unit="ns").start()
    )

    dut.ena.value = 1
    dut.ui_in.value = 1
    dut.uio_in.value = 0
    dut.rst_n.value = 0

    await ClockCycles(dut.clk, 20)

    dut.rst_n.value = 1

    await ClockCycles(dut.clk, 20)

    dut._log.info("Programming XCOM engines through UART")

    await uart_send_packet(dut, [0x01, 0x00, 0x00, 0x11, 0x10])
    await uart_send_packet(dut, [0x01, 0x00, 0x01, 0x00, 0x40])
    await uart_send_packet(dut, [0x01, 0x00, 0x02, 0x00, 0xF0])

    await uart_send_packet(dut, [0x01, 0x01, 0x00, 0x22, 0x10])
    await uart_send_packet(dut, [0x01, 0x01, 0x01, 0x00, 0x40])
    await uart_send_packet(dut, [0x01, 0x01, 0x02, 0x00, 0xF0])

    await uart_send_packet(dut, [0x01, 0x02, 0x00, 0x44, 0x10])
    await uart_send_packet(dut, [0x01, 0x02, 0x01, 0x00, 0x40])
    await uart_send_packet(dut, [0x01, 0x02, 0x02, 0x00, 0xF0])

    await uart_send_packet(dut, [0x01, 0x03, 0x00, 0x88, 0x10])
    await uart_send_packet(dut, [0x01, 0x03, 0x01, 0x00, 0x40])
    await uart_send_packet(dut, [0x01, 0x03, 0x02, 0x00, 0xF0])

    dut._log.info("Sending START ALL command")

    await uart_send_byte(dut, 0x03)

    await ClockCycles(dut.clk, 200)

    dut._log.info("Checking XCOM GPIO outputs")

    assert int(dut.uo_out.value) == 0x11, (
        f"GPIO output low byte incorrect: {dut.uo_out.value}"
    )

    assert int(dut.uio_out.value) == 0x22, (
        f"GPIO output second byte incorrect: {dut.uio_out.value}"
    )

    assert int(dut.uio_oe.value) == 0xFF, (
        f"GPIO output enables incorrect: {dut.uio_oe.value}"
    )

    internal_gpio = int(dut.user_project.gpio_out.value)
    internal_oe = int(dut.user_project.gpio_oe.value)

    assert internal_gpio == 0x88442211, (
        f"All-engine GPIO output incorrect: 0x{internal_gpio:08X}"
    )

    assert internal_oe == 0xFFFFFFFF, (
        f"All-engine GPIO output enables incorrect: 0x{internal_oe:08X}"
    )
    dut._log.info("PASS: Engine 2 internal GPIO = 0x44")
    dut._log.info("PASS: Engine 3 internal GPIO = 0x88")
    dut._log.info("PASS: All four engines verified internally")
    dut._log.info("PASS: Engine 0 GPIO = 0x11")
    dut._log.info("PASS: Engine 1 GPIO = 0x22")
    dut._log.info("PASS: GPIO output enables asserted")
    dut._log.info("XCOM UART QUAD CORE GATE LEVEL TEST PASS")
