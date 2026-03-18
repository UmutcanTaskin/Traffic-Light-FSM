module traffic_light_fsm (
    input  logic       clk,
    input  logic       reset,
    input  logic       TAORB,
    output logic [1:0] LA,    // Light A: 2'b00=Green, 2'b01=Yellow, 2'b10=Red
    output logic [1:0] LB     // Light B: 2'b00=Green, 2'b01=Yellow, 2'b10=Red
);

    // Light encoding
    localparam logic [1:0] GREEN  = 2'b00;
    localparam logic [1:0] YELLOW = 2'b01;
    localparam logic [1:0] RED    = 2'b10;

    // State encoding
    typedef enum logic [1:0] {
        S0 = 2'b00,  // LA=Green,  LB=Red
        S1 = 2'b01,  // LA=Yellow, LB=Red    (timed)
        S2 = 2'b10,  // LA=Red,    LB=Green
        S3 = 2'b11   // LA=Red,    LB=Yellow (timed)
    } state_t;

    state_t current_state, next_state;
    logic [2:0] timer;        // 3-bit counter (counts 0 to 5)
    logic       timer_reset;  // reset the timer
    logic       timer_en;     // enable the timer

    // State register
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            current_state <= S0;
        else
            current_state <= next_state;
    end

    // Timer register
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            timer <= 3'b000;
        else if (timer_reset)
            timer <= 3'b000;
        else if (timer_en)
            timer <= timer + 1;
    end

    // Next-state logic and timer control
    always_comb begin
        // Defaults
        next_state  = current_state;
        timer_reset = 1'b0;
        timer_en    = 1'b0;

        case (current_state)
            S0: begin // LA=Green, LB=Red — wait for ~TAORB
                if (~TAORB) begin
                    next_state  = S1;
                    timer_reset = 1'b1;  // reset timer on entry to S1
                end
            end

            S1: begin // LA=Yellow, LB=Red — hold 5 cycles
                if (timer == 3'd4) begin
                    next_state = S2;
                end else begin
                    timer_en = 1'b1;
                end
            end

            S2: begin // LA=Red, LB=Green — wait for TAORB
                if (TAORB) begin
                    next_state  = S3;
                    timer_reset = 1'b1;  // reset timer on entry to S3
                end
            end

            S3: begin // LA=Red, LB=Yellow — hold 5 cycles
                if (timer == 3'd4) begin
                    next_state = S0;
                end else begin
                    timer_en = 1'b1;
                end
            end

            default: begin
                next_state = S0;
            end
        endcase
    end

    // Output logic
    always_comb begin
        case (current_state)
            S0: begin LA = GREEN;  LB = RED;    end
            S1: begin LA = YELLOW; LB = RED;    end
            S2: begin LA = RED;    LB = GREEN;  end
            S3: begin LA = RED;    LB = YELLOW; end
            default: begin LA = RED; LB = RED;  end
        endcase
    end

endmodule