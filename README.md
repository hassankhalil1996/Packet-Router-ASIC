# 4-Port Packet Router – ASIC Design & Verification

## Project Overview

A 4-port packet router developed in SystemVerilog, targeting a complete ASIC RTL-to-GDSII design flow using open-source EDA tools.

The project focuses on RTL design, functional verification, logic synthesis and physical implementation.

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

## Project Roadmap

- [x] Round-robin arbiter RTL design
- [x] Arbiter functional verification
- [x] Assertions and functional coverage
- [x] Multiple-seed regression testing
- [ ] Arbiter logic synthesis
- [ ] Arbiter physical implementation
- [ ] Input FIFO integration
- [ ] Destination decoder
- [ ] Crossbar implementation
- [ ] Complete packet router integration
- [ ] System-level verification
- [ ] UVM verification
- [ ] Full RTL-to-GDSII flow