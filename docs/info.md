<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

This project implements a configurable 8-bit Galois LFSR
and serial CRC-8 hardware engine using a shared datapath.

An 8-bit state register and an 8-bit configurable polynomial
register support both pseudo-random sequence generation
and CRC calculation.

The command decoder uses three command bits and a shared
8-bit data bus to control the engine.

### Command Interface

| Command | Operation | Data |
|---|---|---|
| 000 | Hold state | Unused |
| 001 | Load LFSR seed | 8-bit seed |
| 010 | Initialize CRC | 8-bit initial value |
| 011 | Load polynomial | 8-bit polynomial |
| 100 | Advance LFSR | Unused |
| 101 | Process CRC bit | Data bit 0 |
| 110 | Reserved | Unused |
| 111 | Reserved | Unused |

Commands execute on rising clock edges when ena is high.
The synchronous active-low reset initializes the state
to 0x01 and the polynomial to 0x1D.

Even polynomial masks are rejected. Zero seeds are
protected in LFSR mode but permitted in CRC mode.

## How to test

### LFSR operation

1. Reset the design.
2. Load polynomial 0x1D using command 011.
3. Load seed 0x01 using command 001.
4. Apply command 100 for 255 clock cycles.
5. Verify that the state visits all 255 nonzero states
   and returns to 0x01.

### CRC-8 operation

1. Load polynomial 0x07 using command 011.
2. Initialize the state to 0x00 using command 010.
3. Send the ASCII string "123456789" one bit at a time,
   MSB first, using command 101.
4. Verify the final output is 0xF4.

## External hardware

No additional peripherals are required beyond a clock,
reset and digital interface for supplying commands and data.