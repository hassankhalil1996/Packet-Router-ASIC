#!/bin/bash

# Compile gate-level simulation
iverilog -g2012 \
    -DGLS \
    -s tb_round_robin_arbiter \
    -o build/arbiter_gls \
    /usr/share/yosys/simcells.v \
    build/round_robin_arbiter_netlist.v \
    tb/tb_round_robin_arbiter.sv || exit 1

# Run 100 randomized simulations
for seed in $(seq 1 100); do
    if ! vvp build/arbiter_gls +SEED=$seed > build/gls_regression.log; then
        echo "FAIL: GLS Seed $seed"
        cat build/gls_regression.log
        exit 1
    fi

    echo "PASS: GLS Seed $seed"
done

echo "PASS: All 100 GLS regression tests"