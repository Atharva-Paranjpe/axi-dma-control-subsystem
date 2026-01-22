module dma_top #(
    parameter int NUM_CH = 4
)(
    input  logic clk,
    input  logic rst_n,

    // AXI-Lite
    input  logic [31:0] s_axi_awaddr,
    input  logic        s_axi_awvalid,
    output logic        s_axi_awready,

    input  logic [31:0] s_axi_wdata,
    input  logic [3:0]  s_axi_wstrb,
    input  logic        s_axi_wvalid,
    output logic        s_axi_wready,

    output logic [1:0]  s_axi_bresp,
    output logic        s_axi_bvalid,
    input  logic        s_axi_bready,

    input  logic [31:0] s_axi_araddr,
    input  logic        s_axi_arvalid,
    output logic        s_axi_arready,

    output logic [31:0] s_axi_rdata,
    output logic [1:0]  s_axi_rresp,
    output logic        s_axi_rvalid,
    input  logic        s_axi_rready,

    // Outputs
    output logic                 irq_out,
    output logic                 dma_enable,
    output logic [NUM_CH-1:0]     ch_enable,
    output logic                 dma_busy      // NEW: global busy
);

    logic [NUM_CH-1:0] ch_done;
    logic [NUM_CH-1:0] ch_done_status;
    logic [NUM_CH-1:0] int_enable;
    logic [NUM_CH-1:0] ch_busy;

    // Control
    dma_axi_lite_if #(
        .NUM_CH(NUM_CH)
    ) u_ctrl (
        .clk            (clk),
        .rst_n          (rst_n),

        .s_axi_awaddr   (s_axi_awaddr),
        .s_axi_awvalid  (s_axi_awvalid),
        .s_axi_awready  (s_axi_awready),

        .s_axi_wdata    (s_axi_wdata),
        .s_axi_wstrb    (s_axi_wstrb),
        .s_axi_wvalid   (s_axi_wvalid),
        .s_axi_wready   (s_axi_wready),

        .s_axi_bresp    (s_axi_bresp),
        .s_axi_bvalid   (s_axi_bvalid),
        .s_axi_bready   (s_axi_bready),

        .s_axi_araddr   (s_axi_araddr),
        .s_axi_arvalid  (s_axi_arvalid),
        .s_axi_arready  (s_axi_arready),

        .s_axi_rdata    (s_axi_rdata),
        .s_axi_rresp    (s_axi_rresp),
        .s_axi_rvalid   (s_axi_rvalid),
        .s_axi_rready   (s_axi_rready),

        .dma_enable     (dma_enable),
        .ch_enable      (ch_enable),
        .ch_done        (ch_done),
        .ch_done_status (ch_done_status),
        .int_enable     (int_enable)
    );

    // Channels
    genvar i;
    generate
        for (i = 0; i < NUM_CH; i++) begin : CH_FSM
            dma_channel_fsm u_fsm (
                .clk        (clk),
                .rst_n      (rst_n),
                .dma_enable (dma_enable),
                .ch_enable  (ch_enable[i]),
                .abort      (1'b0),   // reserved for future
                .ch_len     (8),
                .ch_done    (ch_done[i]),
                .busy       (ch_busy[i])
            );
        end
    endgenerate

    // Interrupt aggregation
    assign irq_out = |(ch_done_status & int_enable);

    // Global busy
    assign dma_busy = |ch_busy;

endmodule
