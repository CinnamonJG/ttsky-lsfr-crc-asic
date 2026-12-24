# Configurable LFSR and CRC Hardware Engine

## Project Overview

A configurable Linear Feedback Shift Register (LFSR) and Cyclic Redundancy Check (CRC) hardware engine designed in Verilog using the Tiny Tapeout SKY130 RTL-to-GDSII flow.

The project focuses on RTL development, functional verification, synthesis, physical implementation, and timing analysis. Physical chip fabrication and shuttle submission are outside the current scope.

## Development Tools

- **Environment:** Fedora Linux, Visual Studio Code
- **RTL & Simulation:** Verilog, Icarus Verilog, GTKWave
- **Verification:** Python 3.13, cocotb 2.1.0
- **ASIC Implementation:** Tiny Tapeout, SKY130 PDK, Yosys, LibreLane, OpenROAD, KLayout
- **Version Control:** Git, GitHub Actions

## Development Roadmap

## Development Roadmap

- [x] Implement and verify an 8-bit shift register
- [x] Implement a maximal-length Fibonacci LFSR
- [x] Verify all 255 nonzero states
- [x] Integrate the Fibonacci LFSR with Tiny Tapeout
- [x] Implement cocotb reference-model verification
- [x] Generate baseline GDSII layout
- [x] Review timing, DRC, and LVS results
- [x] Implement and verify Galois LFSR architecture
- [x] Implement parallel seed loading and shift enable
- [x] Verify zero-seed protection and control priority
- [ ] Implement runtime-configurable feedback polynomial
- [ ] Implement CRC-8 functionality
- [ ] Implement shared-bus command interface
- [ ] Integrate configurable engine with Tiny Tapeout
- [ ] Verify configurable operations and standard CRC test vectors
- [ ] Harden final design and verify physical design checks
- [ ] Compare baseline and final physical implementation metrics

## Current Implementation

### 8-Bit Shift Register

An 8-bit serial-in, parallel-out shift register with a rising-edge clock and synchronous active-low reset. New data enters the LSB while existing bits shift toward the MSB.

- **RTL:** `src/shift_register.v`
- **Testbench:** `test/shift_register_tb.v`

```bash
iverilog -g2012 -Wall -s shift_register_tb -o /tmp/shift_sim src/shift_register.v test/shift_register_tb.v
vvp /tmp/shift_sim
gtkwave /tmp/shift_register.vcd
```

![Shift register simulation](docs/images/Shift_Register_Confirmation.png)

The simulation verifies synchronous reset and serial shifting, producing a final register value of `0xB3`.

### 8-Bit Fibonacci LFSR

The fixed-tap Fibonacci LFSR generates a deterministic maximal-length sequence of 255 nonzero states.

- **Architecture:** 8-bit, left-shifting Fibonacci LFSR
- **Reset seed:** `0x01`
- **Feedback taps:** Bits 7, 5, 4, and 3
- **RTL:** `src/lfsr.v`
- **Testbenches:** `test/lfsr_tb.v`, `test/test.py`

```verilog
assign feedback = q[7] ^ q[5] ^ q[4] ^ q[3];
```

#### Functional Verification

Self-checking Verilog and cocotb testbenches verify correct reset, cycle-by-cycle state transitions, absence of zero states, uniqueness of all 255 nonzero states, and return to the initial seed.

Fault-injection testing successfully detected premature repetition when the feedback network was intentionally reduced to a single tap.

Run the integrated cocotb simulation:

```bash
cd test
source .venv/bin/activate
make
gtkwave tb.fst
```

```text
PASS: First eight states verified
PASS: All 255 unique nonzero states verified
```

![Initial LFSR sequence](docs/images/LFSR_Initial_Sequence.png)
![LFSR return to seed](docs/images/LFSR_Return_To_Seed.png)

#### Physical Implementation Results

The Fibonacci LFSR was integrated into the Tiny Tapeout top-level interface and successfully hardened using the SKY130 RTL-to-GDSII flow.

![Fibonacci LFSR ASIC layout](docs/images/Fibonacci_LFSR_Layout.png)

| Metric | Baseline Result |
|---|---:|
| Process technology | SKY130 |
| Tile size | 1x1 |
| Synthesized cells | 35 |
| D flip-flops | 8 |
| Synthesized cell area | 332.82 µm² |
| Core utilization | 4.24% |
| Timing constraint | 50 MHz |
| Worst reported setup slack | +14.255 ns |
| Worst reported hold slack | +0.123 ns |
| Reported setup/hold violations | 0 |
| Estimated total power | 60.21 µW |
| DRC errors | 0 |
| LVS errors | 0 |
| RTL simulation | PASS |
| Gate-level simulation | PASS |

Post-routing static timing analysis evaluated nine process, voltage, temperature, and interconnect corners. Estimated internal maximum frequencies ranged from 420.32 MHz to 1,142.90 MHz, with a nominal typical-corner estimate of 765.50 MHz.

These are tool-estimated internal timing and power results, not measured silicon performance or validated full-chip maximum operating frequencies.

## Project Status

The Fibonacci LFSR baseline has been implemented, functionally verified, and physically hardened. Tiny Tapeout documentation, DRC, LVS, and gate-level verification have passed.

The next milestone is developing a configurable Galois-based datapath shared between LFSR and CRC operations, followed by reference-model verification and physical implementation.

The baseline implementation will be used for area, timing, and power comparisons against the final design.