# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge


def lfsr_next(state):

    # Extract feedback taps
    bit7 = (state >> 7) & 1
    bit5 = (state >> 5) & 1
    bit4 = (state >> 4) & 1
    bit3 = (state >> 3) & 1

    # Calculate XOR feedback
    feedback = bit7 ^ bit5 ^ bit4 ^ bit3

    # Shift left, limit to 8 bits, and insert feedback
    next_state = ((state << 1) & 0xFF) | feedback

    return next_state


@cocotb.test()
async def test_lfsr(dut):

    # Initialize inputs
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0

    # Generate a 10 MHz clock
    clock = Clock(dut.clk, 100, unit="ns")
    clock.start(start_high=False)

    # Wait for synchronous reset
    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)

    # Verify reset state
    assert int(dut.uo_out.value) == 0x01, "Incorrect reset state"

    # Release reset
    dut.rst_n.value = 1

    # Test first eight known states
    expected_states = [
        0x02, 0x04, 0x08, 0x11,
        0x23, 0x47, 0x8E, 0x1C
    ]

    for i, expected in enumerate(expected_states, start=1):

        await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)

        actual = int(dut.uo_out.value)

        assert actual == expected, (
            f"Cycle {i}: expected 0x{expected:02X}, "
            f"got 0x{actual:02X}"
        )

    dut._log.info("PASS: First eight states verified")

    # Reset hardware before exhaustive verification
    dut.rst_n.value = 0

    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)

    assert int(dut.uo_out.value) == 0x01, "Incorrect reset state"

    dut.rst_n.value = 1

    # Initialize reference model and state tracker
    expected = 0x01
    seen = {0x01}

    # Verify all 255 clock cycles
    for i in range(1, 256):

        await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)

        # Calculate expected state
        expected = lfsr_next(expected)

        # Read actual hardware state
        actual = int(dut.uo_out.value)

        # Compare hardware against reference model
        assert actual == expected, (
            f"Cycle {i}: expected 0x{expected:02X}, "
            f"got 0x{actual:02X}"
        )

        # Check for zero state
        assert actual != 0, f"Zero state at cycle {i}"

        # Detect premature repetition
        if i < 255:
            assert actual not in seen, (
                f"Repeated state 0x{actual:02X} at cycle {i}"
            )

            seen.add(actual)

    # Verify return to seed
    assert actual == 0x01, "Failed to return to seed"

    # Verify all nonzero states were visited
    assert len(seen) == 255, "Not all states visited"

    dut._log.info("PASS: All 255 unique nonzero states verified")