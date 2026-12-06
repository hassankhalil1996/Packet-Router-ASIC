![Language](https://img.shields.io/badge/HDL-SystemVerilog-blue)
![Lint](https://img.shields.io/badge/Lint-Passed-brightgreen)
![Regression](https://img.shields.io/badge/Regression-100%2F100-brightgreen)
![Coverage](https://img.shields.io/badge/Request_Coverage-100%25-brightgreen)

# 4-Port Packet Router – ASIC Design & Verification

## Project Overview

A 4-port packet router developed in SystemVerilog, targeting a complete ASIC RTL-to-GDSII design flow using open-source EDA tools.

The project focuses on RTL design, functional verification, logic synthesis and physical implementation.

## Round-Robin Arbiter Architecture


```mermaid
flowchart LR
    REQ["req[3:0]"]
    READY["ready"]
    GRANT["grant[3:0]"]

    subgraph DUT["Round-Robin Arbiter"]
        direction TB

        SEL["Round-Robin Selection"]
        MUX["Grant MUX"]
        CTRL["State Update Logic"]
        PTR["Priority Pointer Register"]
        LOCK["Grant Lock Registers"]

        SEL --> MUX
        MUX --> CTRL
        CTRL --> PTR
        CTRL --> LOCK
        PTR --> SEL
        LOCK --> MUX
    end

    REQ --> SEL
    READY --> CTRL
    MUX --> GRANT

    classDef comb fill:#dbeafe,stroke:#2563eb,color:#172554
    classDef reg fill:#dcfce7,stroke:#16a34a,color:#14532d
    classDef ctrl fill:#fef3c7,stroke:#d97706,color:#78350f

    class SEL,MUX comb
    class PTR,LOCK reg
    class CTRL ctrl
```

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