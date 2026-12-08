![Language](https://img.shields.io/badge/HDL-SystemVerilog-blue)
![Lint](https://img.shields.io/badge/Lint-Passed-brightgreen)
![Regression](https://img.shields.io/badge/Regression-100%2F100-brightgreen)
![Coverage](https://img.shields.io/badge/Request_Coverage-100%25-brightgreen)

# 4-Port Packet Router – ASIC Design & Verification

## Project Overview

A 4-port packet router developed in SystemVerilog, targeting a complete ASIC RTL-to-GDSII design flow using open-source EDA tools.

The project focuses on RTL design, functional verification, logic synthesis and physical implementation.

<h2>Round-Robin Arbiter Architecture</h2>

<p align="center">
  <img src="docs/images/round_robin_arbiter.png"
       width="850"
       alt="Round-Robin Arbiter Architecture">
</p>

## Current Implementation

### Round-Robin Arbiter

- Parameterized RTL architecture.
- Round-robin arbitration.
- Ready-based transfer control.
- Backpressure handling and grant locking.
- Fair access across requesting ports.

## Verification Results

- Directed functional testing.
- Randomized testing with a reference model.
- SystemVerilog immediate assertions and temporal checks.
- Configurable random seeds.
- 100,000 randomized test cycles across 100 regression runs.
- 100% request combination coverage.
- 100% priority pointer coverage.
- Successful transfer and backpressure coverage for all four ports.
- Clean Verilator lint results.

## Tools

- SystemVerilog
- Verilator
- Icarus Verilog
- Bash
- Linux
- Git


## Logic Synthesis

The round-robin arbiter was synthesized using Yosys
and optimized using ABC.

| Metric | Before ABC | After ABC |
|---|---:|---:|
| Logic cells | 169 | 83 |
| Multiplexers | 91 | 12 |
| Flip-flops | 7 | 7 |

The optimization reduced the generic cell count by 50.9%.

### Synthesized Gate-Level Schematic

![Gate-Level Schematic](docs/images/arbiter_synthesized.svg)


## Gate-Level Simulation (GLS)

Post-synthesis functional verification was performed
using Icarus Verilog and Yosys generic cell models.

- Reusable RTL and gate-level verification testbench.
- 100,000 randomized gate-level simulation cycles.
- 100/100 regression tests passed.
- All functional and assertion checks passed.
- 100% request and pointer coverage (seed 42).
- Automated gate-level regression using Bash.
- Zero-delay functional simulation.

![GLS](https://img.shields.io/badge/GLS-100%2F100_Passed-brightgreen)

## Physical Design – RTL to GDSII

The round-robin arbiter was implemented using the **OpenLane 2 ASIC design flow** and the **SkyWater SKY130 (130nm) technology**, targeting a clock frequency of **100 MHz**.

The physical design flow included:

- Technology Mapping
- Floorplanning
- Power Distribution Network (PDN)
- Standard Cell Placement
- Clock Tree Synthesis (CTS)
- Global and Detailed Routing
- Parasitic Extraction
- Static Timing Analysis (STA)
- Design Rule Checking (DRC)
- Layout Versus Schematic (LVS)
- GDSII Generation

### Full Physical Layout

![Full Physical Layout](docs/images/arbiter_layout.png)

The complete physical layout of the round-robin arbiter, visualized using KLayout. The layout includes standard cells, clock distribution, power distribution, and metal interconnects.

**Die dimensions:** 56.235 × 66.955 µm.

### Detailed Physical Layout

![Detailed Physical Layout](docs/images/arbiter_layout_zoom.png)

A magnified view of the physical implementation, highlighting:

- Standard cell placement and cell boundaries.
- Horizontal and vertical metal routing.
- Inter-layer connections (vias).
- Physical interconnections between logic cells.
- A 1 µm scale bar illustrating the physical dimensions.

### Physical Design Results

| Metric                  |         Result |
| ----------------------- | -------------: |
| Technology              | SKY130 – 130nm |
| Target Clock Frequency  |        100 MHz |
| Die Area                |   3,765.21 µm² |
| Core Utilization        |         48.98% |
| Standard Cell Count     |            124 |
| Estimated Total Power   |       0.476 mW |
| Worst Setup Slack       |      +1.142 ns |
| Worst Hold Slack        |      +0.146 ns |
| Setup Violations        |              0 |
| Hold Violations         |              0 |
| DRC Violations          |              0 |
| LVS Errors              |              0 |
| Antenna Violations      |              0 |
| Maximum Slew Violations |              3 |

### Implementation Status

The initial RTL-to-GDSII flow completed successfully, with clean DRC and LVS results and no reported setup or hold violations.

Further work will focus on resolving maximum slew violations, validating timing constraints, and optimizing Power, Performance, and Area (PPA).


## Project Roadmap

- [x] Round-robin arbiter RTL design
- [x] Arbiter functional verification
- [x] Assertions and functional coverage
- [x] Multiple-seed regression testing
- [x] Arbiter logic synthesis
- [x] Arbiter physical implementation
- [ ] Input FIFO integration
- [ ] Destination decoder
- [ ] Crossbar implementation
- [ ] Complete packet router integration
- [ ] System-level verification
- [ ] UVM verification
- [ ] Full RTL-to-GDSII flow