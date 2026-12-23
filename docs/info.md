<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

This design implements an 8-bit Fibonacci Linear Feedback
Shift Register (LFSR) with XOR feedback taps at bits 7, 5,
4, and 3.

The register uses a synchronous active-low reset that
initializes its state to 0x01.

After reset is released, the LFSR advances on each rising
clock edge and generates a maximal-length sequence of
255 unique nonzero states.

The current register state is available on uo_out[7:0].

## How to test

1. Apply a 10 MHz clock.
2. Assert rst_n low for at least one rising clock edge.
3. Confirm the output is 0x01.
4. Release reset.
5. Verify the initial sequence:
   01, 02, 04, 08, 11, 23, 47, 8E, 1C (hexadecimal).
6. Confirm that the register returns to 0x01 after
   255 clock cycles following reset.

Automated cocotb verification checks every state against
a Python reference model and detects zero states and
premature repetition.

## External hardware

No additional hardware is required beyond a clock source,
reset control, and a means of observing the output pins.