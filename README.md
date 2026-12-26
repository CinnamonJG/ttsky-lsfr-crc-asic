# Configurable LFSR and CRC Hardware Engine

## Overview

A configurable 8-bit Linear Feedback Shift Register (LFSR) and Cyclic Redundancy Check (CRC) hardware engine designed in Verilog using the Tiny Tapeout SKY130 RTL-to-GDSII flow.

The project covers RTL design, functional verification, synthesis, physical implementation, and static timing analysis. Chip fabrication is outside the project scope.

## Architecture

The design uses a shared Galois datapath for LFSR and serial CRC-8 operations, controlled through a three-bit command interface and an eight-bit data bus.

### Features

- Runtime-configurable feedback polynomial
- Parallel seed loading and shift enable
- Shared LFSR and CRC-8 datapath
- Zero-seed protection and invalid polynomial rejection
- Tiny Tapeout integration

### RTL Hierarchy

```text
project.v
└── lfsr_crc_ctrl.v
    └── galois_lfsr.v
```

The original Fibonacci LFSR is retained as a physical implementation baseline.

See [docs/info.md](docs/info.md) for the command interface and operating instructions.

## Functional Verification

| Verification | Result |
|---|---|
| Maximal-length LFSR sequence | 255 unique nonzero states |
| Core Verilog tests | 22/22 passed |
| Command controller verification | PASS |
| System-level cocotb tests | 7/7 passed |
| Randomized reference-model transactions | 5,000 passed |
| CRC-8/SMBUS test vector | `0xF4` |

Verification includes reset and control priority, configurable polynomials, mode switching, state retention, and randomized comparison against a Python reference model.

To run the integrated simulation:

```bash
cd test
source .venv/bin/activate
make
```

## Physical Implementation

### Fibonacci LFSR Baseline

![Fibonacci LFSR ASIC layout](docs/images/Fibonacci_LFSR_Layout.png)

| Metric | Baseline Result |
|---|---:|
| Technology | SKY130 |
| Tile size | 1x1 |
| Synthesized cells | 35 |
| Synthesized cell area | 332.82 µm² |
| Core utilization | 4.24% |
| Clock constraint | 50 MHz |
| Worst setup slack | +14.255 ns |
| Worst hold slack | +0.123 ns |
| Estimated total power | 60.21 µW |
| DRC / LVS errors | 0 / 0 |
| Gate-level verification | PASS |

Timing and power values are tool estimates, not measured silicon results.

### Final Configurable Engine

Final physical implementation and comparison against the Fibonacci baseline are pending.

## Development Tools

Verilog, Python, cocotb, Icarus Verilog, GTKWave, Yosys, LibreLane, OpenROAD, KLayout, SKY130 PDK, Fedora Linux, and GitHub Actions.

## Project Status

- [x] Fibonacci LFSR baseline implementation
- [x] Configurable Galois LFSR and CRC-8 design
- [x] Command interface and Tiny Tapeout integration
- [x] Directed and randomized functional verification
- [ ] Final physical implementation and sign-off checks
- [ ] Baseline and final implementation comparison