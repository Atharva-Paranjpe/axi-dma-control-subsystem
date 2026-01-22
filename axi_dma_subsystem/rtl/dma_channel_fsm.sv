module dma_channel_fsm (
    input  logic        clk,
    input  logic        rst_n,

    input  logic        dma_enable,
    input  logic        ch_enable,
    input  logic        abort,       // NEW: clean abort

    input  logic [31:0] ch_len,       // transfer length in beats

    output logic        ch_done,
    output logic        busy           // NEW: channel busy
);

    typedef enum logic [1:0] {
        IDLE,
        RUN,
        DONE
    } state_t;

    state_t state, next_state;
    logic [31:0] len_cnt;

    // State register
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= IDLE;
        else
            state <= next_state;
    end

    // Length counter
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            len_cnt <= 32'd0;
        else if (state == IDLE && dma_enable && ch_enable)
            len_cnt <= ch_len;
        else if (state == RUN)
            len_cnt <= len_cnt - 1;
    end

    // Next-state logic
    always_comb begin
        next_state = state;
        case (state)
            IDLE: begin
                if (dma_enable && ch_enable && ch_len != 0)
                    next_state = RUN;
            end
            RUN: begin
                if (abort)
                    next_state = IDLE;
                else if (len_cnt == 32'd1)
                    next_state = DONE;
            end
            DONE: begin
                next_state = IDLE;
            end
        endcase
    end

    // Outputs
    assign ch_done = (state == DONE);
    assign busy    = (state == RUN);

endmodule
