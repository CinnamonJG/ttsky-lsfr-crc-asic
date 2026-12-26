import cocotb
import random
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, Timer


CMD_HOLD = 0b000
CMD_LFSR_SEED = 0b001
CMD_CRC_INIT = 0b010
CMD_LOAD_POLY = 0b011
CMD_LFSR_STEP = 0b100
CMD_CRC_STEP = 0b101

def model_step(state, polynomial, command, data, ena, rst_n):

    # Only the lower three command bits are connected
    command &= 0x07

    # Highest priority: reset
    if not rst_n:
        return 0x01, 0x1D

    # Disabled controller retains both registers
    if not ena:
        return state, polynomial

    if command == CMD_LFSR_SEED:
        state = data if data != 0 else 0x01

    elif command == CMD_CRC_INIT:
        state = data

    elif command == CMD_LOAD_POLY:
        if polynomial_is_valid(data):
            polynomial = data

    elif command == CMD_LFSR_STEP:
        if state == 0:
            state = 0x01
        else:
            state = lfsr_next(state, polynomial)

    elif command == CMD_CRC_STEP:
        feedback = ((state >> 7) & 1) ^ (data & 1)
        state = (state << 1) & 0xFF

        if feedback:
            state ^= polynomial

    # Hold and reserved commands retain both registers

    return state, polynomial

async def send_cmd(dut, command, data=0, ena=1, rst_n=1):

    await FallingEdge(dut.clk)

    dut.ena.value = ena
    dut.rst_n.value = rst_n
    dut.uio_in.value = command
    dut.ui_in.value = data

    await RisingEdge(dut.clk)
    await Timer(20, unit="ns")

    return int(dut.uo_out.value)


def polynomial_is_valid(polynomial):
    return bool(polynomial & 1)

async def reset_dut(dut):
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0

    clock = Clock(dut.clk, 100, unit="ns")
    clock.start(start_high=False)

    await RisingEdge(dut.clk)
    await Timer(20, unit="ns")

    assert int(dut.uo_out.value) == 0x01

    dut.rst_n.value = 1

def lfsr_next(state, polynomial):
    feedback = (state >> 7) & 1
    shifted = (state << 1) & 0xFF

    return shifted ^ (polynomial if feedback else 0)


@cocotb.test()
async def test_lfsr(dut):

    await reset_dut(dut)

    state = await send_cmd(dut, CMD_LFSR_SEED, 0x01)

    assert state == 0x01

    seen = {0x01}
    expected = 0x01

    for cycle in range(1, 256):

        expected = lfsr_next(expected, 0x1D)

        actual = await send_cmd(dut, CMD_LFSR_STEP)

        assert actual == expected, (
            f"Cycle {cycle}: expected {expected:02X}, "
            f"got {actual:02X}"
        )

        assert actual != 0

        if cycle < 255:
            assert actual not in seen
            seen.add(actual)
        else:
            assert actual == 0x01

    assert len(seen) == 255

    dut._log.info("PASS: All 255 LFSR states verified")

@cocotb.test()
async def test_polynomial(dut):

    await reset_dut(dut)

    # Configure a new polynomial
    assert await send_cmd(dut, CMD_LFSR_SEED, 0x80) == 0x80
    assert await send_cmd(dut, CMD_LOAD_POLY, 0x07) == 0x80
    assert await send_cmd(dut, CMD_LFSR_STEP) == 0x07

    # Reject invalid polynomials
    for invalid_poly in [0x00, 0x02]:

        assert await send_cmd(dut, CMD_LFSR_SEED, 0x80) == 0x80
        assert await send_cmd(dut, CMD_LOAD_POLY, invalid_poly) == 0x80
        assert await send_cmd(dut, CMD_LFSR_STEP) == 0x07

    dut._log.info("PASS: Polynomial configuration and protection")

@cocotb.test()
async def test_crc(dut):

    await reset_dut(dut)

    await send_cmd(dut, CMD_LOAD_POLY, 0x07)
    assert await send_cmd(dut, CMD_CRC_INIT, 0x00) == 0x00

    message = b"123456789"

    expected_bytes = [
        0x97, 0x72, 0xC0,
        0xC2, 0x63 ^ 0xA8, 0xFD,
        0x78, 0xC7, 0xF4
    ]

    for index, byte in enumerate(message):

        for bit in range(7, -1, -1):

            data_bit = (byte >> bit) & 1

            actual = await send_cmd(
                dut, CMD_CRC_STEP, data_bit
            )

        assert actual == expected_bytes[index], (
            f"Byte {index + 1}: expected "
            f"{expected_bytes[index]:02X}, got {actual:02X}"
        )

    assert actual == 0xF4

    dut._log.info("PASS: CRC-8 standard test vector")

@cocotb.test()
async def test_commands(dut):

    await reset_dut(dut)

    assert await send_cmd(dut, CMD_LFSR_SEED, 0x80) == 0x80

    for command in [CMD_HOLD, 0b110, 0b111]:

        for data in [0x00, 0x55, 0xFF]:

            assert await send_cmd(dut, command, data) == 0x80

    # Confirm ignored data does not affect LFSR operation
    assert await send_cmd(dut, CMD_LFSR_STEP, 0xFF) == 0x1D

    dut._log.info("PASS: Hold and reserved commands")

@cocotb.test()
async def test_enable(dut):

    await reset_dut(dut)

    assert await send_cmd(dut, CMD_LFSR_SEED, 0x80) == 0x80

    # All commands must be ignored while disabled
    for command in range(8):

        actual = await send_cmd(dut, command, 0x55, ena=0)

        assert actual == 0x80, (
            f"State changed while disabled: command {command}"
        )

    # Re-enable and verify polynomial was retained
    assert await send_cmd(dut, CMD_LFSR_STEP) == 0x1D

    # Verify reset works even while disabled
    await FallingEdge(dut.clk)

    dut.ena.value = 0
    dut.rst_n.value = 0

    await RisingEdge(dut.clk)
    await Timer(20, unit="ns")

    assert int(dut.uo_out.value) == 0x01

    dut._log.info("PASS: Enable and reset behaviour")

@cocotb.test()
async def test_io(dut):

    await reset_dut(dut)

    # Bidirectional pins must never be driven
    assert int(dut.uio_oe.value) == 0
    assert int(dut.uio_out.value) == 0

    # High unused input bits must not affect decoding
    actual = await send_cmd(
        dut, CMD_LFSR_SEED | 0xF8, 0xA5
    )

    assert actual == 0xA5

    for command in range(8):

        await send_cmd(dut, command | 0xF8, 0xFF)

        assert int(dut.uio_oe.value) == 0
        assert int(dut.uio_out.value) == 0

    dut._log.info("PASS: Tiny Tapeout I/O handling")

@cocotb.test()
async def test_randomized(dut):

    await reset_dut(dut)

    # Fixed seed for reproducible testing
    rng = random.Random(2027)

    expected_state = 0x01
    expected_poly = 0x1D

    coverage = [0] * 8
    reset_count = 0
    disabled_count = 0

    for cycle in range(5000):

        # Randomize all eight input pins
        command = rng.randrange(256)
        data = rng.randrange(256)

        # Increase frequency of zero-value corner cases
        if rng.random() < 0.1:
            data = 0

        ena = int(rng.random() < 0.85)
        rst_n = int(rng.random() >= 0.02)

        if not rst_n:
            reset_count += 1
        elif not ena:
            disabled_count += 1
        else:
            coverage[command & 0x07] += 1

        # Update software reference model
        expected_state, expected_poly = model_step(
            expected_state,
            expected_poly,
            command,
            data,
            ena,
            rst_n
        )

        # Apply identical inputs to the actual hardware
        actual = await send_cmd(
            dut,
            command,
            data,
            ena,
            rst_n
        )

        # Compare hardware against reference model
        assert actual == expected_state, (
            f"Mismatch at cycle {cycle}: "
            f"cmd={command & 7:03b}, "
            f"data={data:02X}, "
            f"ena={ena}, rst_n={rst_n}, "
            f"expected={expected_state:02X}, "
            f"actual={actual:02X}"
        )

        assert int(dut.uio_oe.value) == 0
        assert int(dut.uio_out.value) == 0

    # Verify every command was exercised
    assert all(count > 0 for count in coverage)
    assert reset_count > 0
    assert disabled_count > 0

    for command, count in enumerate(coverage):
        dut._log.info(
            f"Command {command:03b}: {count} executions"
        )

    dut._log.info(f"Reset cycles: {reset_count}")
    dut._log.info(f"Disabled cycles: {disabled_count}")
    dut._log.info("PASS: 5000 randomized transactions verified")