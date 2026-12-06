module round_robin_arbiter #(
    parameter NUM_PORTS = 4
)(
    input  logic clk,
    input  logic rst_n,
    input  logic [NUM_PORTS-1:0] req,
    input  logic ready,
    output logic [NUM_PORTS-1:0] grant
);

    localparam PTR_WIDTH =
        (NUM_PORTS > 1) ? $clog2(NUM_PORTS) : 1;

    logic [PTR_WIDTH-1:0] priority_ptr;

    logic locked;
    logic [NUM_PORTS-1:0] locked_grant;

    logic [PTR_WIDTH-1:0] index;
    logic found;

    always_comb begin
        grant = '0;
        found = 1'b0;
        index = 0;

        if (locked) begin
            grant = locked_grant;
        end
        else begin
            for (int i = 0; i < NUM_PORTS; i++) begin

                index = PTR_WIDTH'(
                    (int'(priority_ptr) + i) % NUM_PORTS
                );

                if (req[index] && !found) begin
                    grant[index] = 1'b1;
                    found = 1'b1;
                end

            end
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            locked <= 1'b0;
            locked_grant <= '0;
        end
        else if (locked) begin
            if (ready) begin
                locked <= 1'b0;
                locked_grant <= '0;
            end
        end
        else if (!ready && (|grant)) begin
            locked <= 1'b1;
            locked_grant <= grant;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            priority_ptr <= '0;
        end
        else if (ready && (|grant)) begin
            for (int i = 0; i < NUM_PORTS; i++) begin
                if (grant[i]) begin
                    priority_ptr <= PTR_WIDTH'(
                        (i + 1) % NUM_PORTS
                    );
                end
            end
        end
    end

endmodule
