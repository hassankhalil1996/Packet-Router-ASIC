#!/bin/bash

# Run 100 randomized simulations
for seed in $(seq 1 100); do
    vvp arbiter_sim +SEED=$seed > regression.log

    if [ $? -ne 0 ]; then
        echo "FAIL: Seed $seed"
        cat regression.log
        exit 1
    fi

    echo "PASS: Seed $seed"
done

echo "PASS: All 100 regression tests"