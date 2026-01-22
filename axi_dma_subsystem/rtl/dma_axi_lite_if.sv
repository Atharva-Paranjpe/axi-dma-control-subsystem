module dma_axi_lite_if #(
    parameter int NUM_CH = 4
)(
    input  logic        clk,
    input  logic        rst_n,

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

    // Control
    output logic                 dma_enable,
    output logic [NUM_CH-1:0]     ch_enable,

    // NEW: interrupt/status
    input  logic [NUM_CH-1:0]     ch_done,
    output logic [NUM_CH-1:0]     ch_done_status,
    output logic [NUM_CH-1:0]     int_enable
);

    // -----------------------------
    // AXI defaults
    // -----------------------------
    assign s_axi_awready = 1'b1;
    assign s_axi_wready  = 1'b1;
    assign s_axi_arready = 1'b1;
    assign s_axi_bresp   = 2'b00;
    assign s_axi_rresp   = 2'b00;
    assign s_axi_rvalid  = s_axi_arvalid;

    // -----------------------------
    // Write response handling
    // -----------------------------
    logic bvalid_r;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            bvalid_r <= 1'b0;
        else if (s_axi_awvalid && s_axi_wvalid)
            bvalid_r <= 1'b1;
        else if (bvalid_r && s_axi_bready)
            bvalid_r <= 1'b0;
    end

    assign s_axi_bvalid = bvalid_r;

    // -----------------------------
    // Registers
    // -----------------------------
    logic reg_dma_enable;
    logic [NUM_CH-1:0] reg_ch_enable;
    logic [NUM_CH-1:0] reg_int_enable;
    logic [NUM_CH-1:0] reg_done_status;

    integer i;

    // -----------------------------
    // WRITE COMMIT
    // -----------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            reg_dma_enable <= 1'b0;
            reg_ch_enable  <= '0;
            reg_int_enable <= '0;
            reg_done_status <= '0;
        end else begin

            // Latch DONE pulses (hardware set)
            reg_done_status <= reg_done_status | ch_done;

            // Software writes
            if (s_axi_awvalid && s_axi_wvalid) begin

                // DMA enable
                if (s_axi_awaddr == 32'h0000_0004)
                    reg_dma_enable <= s_axi_wdata[0];

                // Per-channel regs
                for (i = 0; i < NUM_CH; i++) begin
                    // CH enable
                    if (s_axi_awaddr == (32'h0000_0100 + i*32'h20))
                        reg_ch_enable[i] <= s_axi_wdata[0];

                    // Interrupt enable
                    if (s_axi_awaddr == (32'h0000_0110 + i*32'h20))
                        reg_int_enable[i] <= s_axi_wdata[0];

                    // DONE status clear (W1C)
                    if (s_axi_awaddr == (32'h0000_0114 + i*32'h20))
                        reg_done_status[i] <= reg_done_status[i] & ~s_axi_wdata[0];
                end
            end
        end
    end

    // -----------------------------
    // Read logic
    // -----------------------------
    always_comb begin
        s_axi_rdata = 32'h0;

        if (s_axi_araddr == 32'h0000_0004)
            s_axi_rdata = {31'b0, reg_dma_enable};

        for (int j = 0; j < NUM_CH; j++) begin
            if (s_axi_araddr == (32'h0000_0100 + j*32'h20))
                s_axi_rdata = {31'b0, reg_ch_enable[j]};

            if (s_axi_araddr == (32'h0000_0110 + j*32'h20))
                s_axi_rdata = {31'b0, reg_int_enable[j]};

            if (s_axi_araddr == (32'h0000_0114 + j*32'h20))
                s_axi_rdata = {31'b0, reg_done_status[j]};
        end
    end

    assign dma_enable     = reg_dma_enable;
    assign ch_enable      = reg_ch_enable;
    assign int_enable     = reg_int_enable;
    assign ch_done_status = reg_done_status;

endmodule
