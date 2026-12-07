`timescale 1ns/1ps

module tb_round_robin_arbiter;

    localparam NUM_PORTS = 4;

    logic clk;
    logic rst_n;
    logic [NUM_PORTS-1:0] req;
    logic ready;
    logic [NUM_PORTS-1:0] grant;

    `ifdef GLS
        round_robin_arbiter dut (
    `else
        round_robin_arbiter #(
            .NUM_PORTS(NUM_PORTS)
        ) dut (
    `endif
            .clk(clk),
            .rst_n(rst_n),
            .req(req),
            .ready(ready),
            .grant(grant)
        );

    task reset_dut;
        rst_n = 1'b0;
        req   = '0;
        ready = 1'b0;

        repeat (2) @(negedge clk);

        rst_n = 1'b1;
    endtask

    // Clock generation
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Random seed configuration
    int seed;
    int random_init;

    int expected_ptr;

    logic [NUM_PORTS-1:0] expected_grant;
    logic [NUM_PORTS-1:0] pending_req;

    logic expected_locked;
    logic [NUM_PORTS-1:0] expected_locked_grant;

    // Previous-cycle signals for temporal assertion checks
    logic [NUM_PORTS-1:0] prev_grant; // Previous grant value
    logic prev_ready;               // Previous output readiness
    logic prev_valid;               // Indicates valid previous-cycle data

    // Functional coverage counters
    int total_cycles = 0;
    int total_transfers = 0;
    int stall_cycles = 0;
    int idle_cycles = 0;

    // Per-port coverage counters
    int port_transfers [NUM_PORTS];
    int port_stalls [NUM_PORTS];

    // Coverage bitmaps
    logic [(2**NUM_PORTS)-1:0] req_coverage = '0;
    logic [NUM_PORTS-1:0] ptr_coverage = '0;

    // Generate functional coverage report
    task report_coverage;

        $display("\n========== FUNCTIONAL COVERAGE ==========");

        // General statistics
        $display("Total cycles:       %0d", total_cycles);
        $display("Successful transfers: %0d", total_transfers);
        $display("Backpressure cycles:  %0d", stall_cycles);
        $display("Idle cycles:          %0d", idle_cycles);

        // Per-port statistics
        for (int i = 0; i < NUM_PORTS; i++) begin
            $display("Port %0d: Transfers = %0d, Stalls = %0d",
                    i, port_transfers[i], port_stalls[i]);
        end

        // Request combination coverage
        $display("Request coverage: %0d/%0d (%.2f%%)",
                $countones(req_coverage),
                2**NUM_PORTS,
                100.0 * $countones(req_coverage) / (2**NUM_PORTS));

        // Priority pointer coverage
        $display("Pointer coverage: %0d/%0d (%.2f%%)",
                $countones(ptr_coverage),
                NUM_PORTS,
                100.0 * $countones(ptr_coverage) / NUM_PORTS);
        
        // Identify uncovered request combinations
        $display("\nMissing request combinations:");

        for (int i = 0; i < 2**NUM_PORTS; i++) begin
            if (!req_coverage[i])
                $display("Missing: %b", NUM_PORTS'(i));
        end

        $display("=========================================\n");

    endtask

    function automatic logic [NUM_PORTS-1:0] calculate_grant(
        input logic [NUM_PORTS-1:0] requests,
        input int ptr
    );

        int idx;

        calculate_grant = '0;

        for (int i = 0; i < NUM_PORTS; i++) begin
            idx = (ptr + i) % NUM_PORTS;

            if (requests[idx]) begin
                calculate_grant[idx] = 1'b1;
                return calculate_grant;
            end
        end

    endfunction

    initial begin

        // Read seed from command line or use default
        if (!$value$plusargs("SEED=%d", seed))
            seed = 42;

        // Print seed for reproducibility
        $display("Random seed: %0d", seed);

        // Initialize random number generator
        random_init = $urandom(seed);
        // Test 1: Reset
        rst_n = 1'b0;
        req   = '0;
        ready = 1'b0;

        #10;

        if (grant !== '0)
            $fatal(1, "Reset test failed");

        $display("PASS: Reset test");

        rst_n = 1'b1;

        // Test 2: Single active request
        req   = 4'b0100;
        ready = 1'b1;

        #1;

        if (grant !== 4'b0100)
            $fatal(1, "Single request test failed");

        $display("PASS: Single request test");

        // Test 3: Round-robin fairness
        req   = 4'b1111;
        ready = 1'b1;

        #1;

        for (int i = 0; i < 8; i++) begin

            if (grant !== (4'b0001 << (i % NUM_PORTS)))
                $fatal(1, "Round-robin test failed at iteration %0d", i);

            @(posedge clk);
            #1;

        end

        $display("PASS: Round-robin fairness test");

        reset_dut();

        // Test 4: Sparse requests
        req   = 4'b1010;
        ready = 1'b1;

        #1;

        for (int i = 0; i < 8; i++) begin

            if (grant !== ((i % 2 == 0) ? 4'b0010 : 4'b1000))
                $fatal(1, "Sparse request test failed at iteration %0d", i);

            @(posedge clk);
            #1;

        end

        $display("PASS: Sparse request test");

        // Test 5: Backpressure
        reset_dut();

        req   = 4'b1101;
        ready = 1'b0;

        #1;

        repeat (5) begin
            @(posedge clk);
            #1;

            if (grant !== 4'b0001)
                $fatal(1, "Backpressure test failed");
        end

        // Release backpressure
        ready = 1'b1;

        @(posedge clk);
        #1;

        if (grant !== 4'b0100)
            $fatal(1, "Backpressure release failed");

        $display("PASS: Backpressure test");

        // Test 6: Grant stability
        reset_dut();

        req   = 4'b0100;
        ready = 1'b0;

        // Allow the arbiter to lock the grant
        @(posedge clk);
        #1;

        if (grant !== 4'b0100)
            $fatal(1, "Initial grant failed");

        // New requests arrive
        req = 4'b1111;

        #1;

        repeat (3) begin
            if (grant !== 4'b0100)
                $fatal(1, "Grant stability failed");

            @(posedge clk);
            #1;
        end

        // Release backpressure
        ready = 1'b1;
        #1;

        if (grant !== 4'b0100)
            $fatal(1, "Grant changed before transfer");

        // Complete the transfer
        @(posedge clk);
        #1;

        if (grant !== 4'b1000)
            $fatal(1, "Arbitration after unlock failed");

        $display("PASS: Grant stability test");

        // Directed test: Idle operation
        reset_dut();

        req = '0;
        ready = 1'b1;

        repeat (5) begin
            @(posedge clk);
            #1;

            if (grant !== '0)
                $fatal(1, "Unexpected grant during idle");
        end

        $display("PASS: Idle test");

        // Test 7: Randomized verification
        reset_dut();

        expected_ptr          = 0;
        expected_grant        = '0;
        expected_locked       = 1'b0;
        expected_locked_grant = '0;
        pending_req           = '0;

        for (int cycle = 0; cycle < 1000; cycle++) begin

            // 1. Generate random inputs
            req   = pending_req | 4'($urandom_range(15, 0));
            ready = 1'($urandom_range(1, 0));

            #1;

            // 2. Calculate expected grant
            if (expected_locked)
                expected_grant = expected_locked_grant;
            else
                expected_grant = calculate_grant(req, expected_ptr);

            // 3. Compare actual and expected grant
            if (grant !== expected_grant)
                $fatal(1,
                    "Cycle %0d: req=%b ready=%b expected=%b actual=%b",
                    cycle, req, ready, expected_grant, grant);

            // 4. Check for successful transfer
            if (ready && (|expected_grant)) begin

                // Update priority pointer
                for (int i = 0; i < NUM_PORTS; i++) begin
                    if (expected_grant[i])
                        expected_ptr = (i + 1) % NUM_PORTS;
                end

                // Release lock
                expected_locked       = 1'b0;
                expected_locked_grant = '0;

                // Remove the served request
                pending_req = req & ~expected_grant;

            end
            else begin

                // No successful transfer
                pending_req = req;

                // Lock the selected grant
                if (|expected_grant) begin
                    expected_locked       = 1'b1;
                    expected_locked_grant = expected_grant;
                end

            end

            // 5. Allow DUT to update its state
            @(posedge clk);
            @(negedge clk);

        end

        $display("PASS: Randomized test (1000 cycles)");

        $display("PASS: All basic assertion checks");
        $display("PASS: Temporal assertion - Grant stability");

        // Print functional coverage results
        report_coverage();
        $finish;
    end

    always @(posedge clk) begin
        if (rst_n) begin

            // Assertion 1: At most one grant
            assert ($onehot0(grant))
            else $fatal(1, "Multiple grants detected");

            // Assertion 2: Grant only active requests
            assert ((grant & req) === grant)
            else $fatal(1, "Inactive port granted");

            // Assertion 3: No requests means no grant
            if (req == '0) begin
                assert (grant === '0)
                else $fatal(1, "Grant without request");
            end

            // Assertion 4: Active requests must receive a grant
            if (req != '0) begin
                assert (grant != '0)
                else $fatal(1, "Missing grant");
            end

        end
    end

    // Temporal assertion: Verify grant stability during backpressure
    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
            // Clear previous-cycle history during reset
            prev_grant <= '0;
            prev_ready <= 1'b0;
            prev_valid <= 1'b0;
        end
        else begin

            // If a grant was stalled in the previous cycle,
            // it must remain unchanged in the current cycle
            if (prev_valid && !prev_ready && (|prev_grant)) begin
                assert (grant === prev_grant)
                else $fatal(1, "Grant changed during backpressure");
            end

            // Store current signal values for the next cycle
            prev_grant <= grant;
            prev_ready <= ready;
            prev_valid <= 1'b1;

        end
    end

    // Functional coverage monitor
    always @(posedge clk) begin
        if (rst_n) begin

            total_cycles++;

            // Record request combinations
            req_coverage[req] = 1'b1;

            // Record priority pointer values
            ptr_coverage[dut.priority_ptr] = 1'b1;

            // Count idle cycles
            if (req == '0)
                idle_cycles++;

            // Count successful transfers
            if (ready && (|grant)) begin
                total_transfers++;

                for (int i = 0; i < NUM_PORTS; i++) begin
                    if (grant[i])
                        port_transfers[i]++;
                end
            end

            // Count backpressure cycles
            if (!ready && (|grant)) begin
                stall_cycles++;

                for (int i = 0; i < NUM_PORTS; i++) begin
                    if (grant[i])
                        port_stalls[i]++;
                end
            end

        end
    end

endmodule