# Configurable LFSR and CRC Hardware Engine

## Overview

An 8-bit configurable Linear Feedback Shift Register (LFSR)
and Cyclic Redundancy Check (CRC) hardware engine designed in
Verilog and physically implemented using the Tiny Tapeout
SKY130 RTL-to-GDSII flow.

The project covers RTL design, functional verification,
synthesis, placement and routing, static timing analysis,
and physical design verification. Chip fabrication is
outside the project scope.

## Architecture

- Shared 8-bit Galois LFSR and CRC datapath
- Runtime-configurable feedback polynomial
- Parallel seed loading and state retention
- LFSR zero-state protection
- Serial CRC-8 processing
- Shared 8-bit data bus and 3-bit command interface
- Tiny Tapeout top-level integration

| Module | Function |
|---|---|
| `galois_lfsr.v` | Configurable LFSR/CRC datapath |
| `lfsr_crc_ctrl.v` | Command decoding and control |
| `project.v` | Tiny Tapeout interface |

See [interface documentation](docs/info.md) for the pinout
and supported commands.

## Verification

- Verified all 255 unique nonzero LFSR states
- Passed 22 standalone Verilog testbench checks
- Verified CRC-8 using the standard `123456789` test vector,
  producing `0xF4`
- Passed seven cocotb tests, including 5,000 randomized
  transactions against a Python reference model
- Passed RTL and gate-level simulation

Run the integrated verification suite:

```bash
cd test
source .venv/bin/activate
make
```

## Physical Implementation

The original fixed-tap Fibonacci LFSR was hardened as a
baseline before developing the configurable Galois engine.

### Final ASIC Layout

![Final ASIC layout](docs/images/Final_LFSR_CRC_Layout.png)

### Implementation Results

| Metric | Fibonacci Baseline | Final Engine |
|---|---:|---:|
| Technology | SKY130 | SKY130 |
| Tile size | 1x1 | 1x1 |
| Standard-cell area | 699.42 µm² | 1680.36 µm² |
| Core utilization | 4.24% | 10.19% |
| Routing length | 505 µm | 2949 µm |
| Clock constraint | 50 MHz | 50 MHz |
| Worst setup slack | +14.255 ns | +10.156 ns |
| Worst hold slack | +0.123 ns | +0.110 ns |
| Estimated internal Fmax (worst corner) | 420.32 MHz | 209.27 MHz |
| Reported power estimate | 60.21 µW | 127.61 µW |
| Setup/hold violations | 0 | 0 |
| Slew/fanout/capacitance violations | 0 | 0 |
| DRC errors | 0 | 0 |
| LVS errors | 0 | 0 |
| Gate-level simulation | PASS | PASS |

Timing and power figures are tool estimates, not measured
silicon performance.

### Physical Design Optimization

Initial physical implementation exhibited maximum transition
violations at slow timing corners. Iterative optimization
of repair margins, timing corners, and maximum fanout
eliminated the remaining slew violations across all nine
analysis corners while maintaining positive setup and hold
slack and passing functional verification.

## Development Tools

- Verilog, Icarus Verilog, GTKWave
- Python, cocotb
- Yosys, LibreLane, OpenROAD, KLayout
- Tiny Tapeout, SkyWater SKY130 PDK
- Fedora Linux, Git, GitHub Actions

## Project Status

Complete — RTL development, functional verification,
physical implementation, and the reported timing,
electrical, DRC and LVS checks have passed.