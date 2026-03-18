module tb_traffic_light_controller;

    logic       clk;
    logic       reset;
    logic       TAORB;
    logic [1:0] LA;
    logic [1:0] LB;

    // Light encoding (for display)
    function string light_str(input logic [1:0] light);
        case (light)
            2'b00:   return "GREEN ";
            2'b01:   return "YELLOW";
            2'b10:   return "RED   ";
            default: return "UNDEF ";
        endcase
    endfunction

    // Instantiate DUT
    traffic_light_fsm dut (
        .clk   (clk),
        .reset (reset),
        .TAORB (TAORB),
        .LA    (LA),
        .LB    (LB)
    );

    // Clock generation: 10ns period
    initial clk = 0;
    always #5 clk = ~clk;

    // Monitor
    always @(posedge clk) begin
        $display("Time=%0t | State=%0d | TAORB=%b | LA=%s | LB=%s",
                 $time, dut.current_state, TAORB, light_str(LA), light_str(LB));
    end

    // Stimulus
    initial begin
        $display("=== Traffic Light Controller Testbench ===");

        // Reset
        reset = 1; TAORB = 1;
        @(posedge clk);
        @(posedge clk);
        reset = 0;

        // S0: LA=Green, LB=Red — TAORB=1, should stay in S0
        $display("\n--- S0: TAORB=1, stay in S0 ---");
        repeat (3) @(posedge clk);

        // Transition S0 -> S1: set TAORB=0
        $display("\n--- ~TAORB: S0 -> S1 (Yellow for 5 cycles) ---");
        TAORB = 0;
        repeat (6) @(posedge clk);  // 1 transition + 5 cycles in S1 then into S2

        // S2: LA=Red, LB=Green — TAORB=0, should stay in S2
        $display("\n--- S2: TAORB=0, stay in S2 ---");
        repeat (3) @(posedge clk);

        // Transition S2 -> S3: set TAORB=1
        $display("\n--- TAORB=1: S2 -> S3 (Yellow for 5 cycles) ---");
        TAORB = 1;
        repeat (6) @(posedge clk);  // 1 transition + 5 cycles in S3 then back to S0

        // Back in S0
        $display("\n--- Back in S0 ---");
        repeat (3) @(posedge clk);

        $display("\n=== Test Complete ===");
        $finish;
    end

endmodule