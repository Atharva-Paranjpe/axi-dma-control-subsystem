`timescale 1ns/1ps

module tb_dma_top;

    logic clk;
    logic rst_n;

    logic [31:0] awaddr;
    logic        awvalid;
    logic        awready;

    logic [31:0] wdata;
    logic [3:0]  wstrb;
    logic        wvalid;
    logic        wready;

    logic [1:0]  bresp;
    logic        bvalid;
    logic        bready;

    logic [31:0] araddr;
    logic        arvalid;
    logic        arready;

    logic [31:0] rdata;
    logic [1:0]  rresp;
    logic        rvalid;
    logic        rready;

    // Clock
    initial clk = 0;
    always #5 clk = ~clk; // 100 MHz

    // DUT
    dma_top dut (
        .clk(clk),
        .rst_n(rst_n),

        .s_axi_awaddr (awaddr),
        .s_axi_awvalid(awvalid),
        .s_axi_awready(awready),

        .s_axi_wdata  (wdata),
        .s_axi_wstrb  (wstrb),
        .s_axi_wvalid (wvalid),
        .s_axi_wready (wready),

        .s_axi_bresp  (bresp),
        .s_axi_bvalid (bvalid),
        .s_axi_bready (bready),

        .s_axi_araddr (araddr),
        .s_axi_arvalid(arvalid),
        .s_axi_arready(arready),

        .s_axi_rdata  (rdata),
        .s_axi_rresp  (rresp),
        .s_axi_rvalid (rvalid),
        .s_axi_rready (rready)
    );

    // ----------------------------
    // AXI write task (compliant)
    // ----------------------------
    task axi_write(input [31:0] addr, input [31:0] data);
        begin
            @(posedge clk);
            awaddr  <= addr;
            wdata   <= data;
            wstrb   <= 4'hF;
            awvalid <= 1'b1;
            wvalid  <= 1'b1;

            wait (awready && wready);
            @(posedge clk);
            awvalid <= 0;
            wvalid  <= 0;

            wait (bvalid);
            @(posedge clk);
        end
    endtask

    // ----------------------------
    // Test sequence
    // ----------------------------
    initial begin
        $dumpfile("sim/dma_top.vcd");
        $dumpvars(0, tb_dma_top);

        // Defaults
        awaddr  = 0;
        awvalid = 0;
        wdata   = 0;
        wvalid  = 0;
        wstrb   = 0;
        araddr  = 0;
        arvalid = 0;
        rready  = 0;
        bready  = 1'b1;   // Always ready (industry standard)

        // Reset
        rst_n = 0;
        repeat (10) @(posedge clk);
        rst_n = 1;

        // ----------------------------
        // Program DMA (DIRECTED TEST)
        // ----------------------------
        axi_write(32'h0000_0004, 32'h1);           // DMA enable
        axi_write(32'h0000_0104, 32'h8000_0000);   // SRC
        axi_write(32'h0000_0108, 32'h9000_0000);   // DST
        axi_write(32'h0000_010C, 32'h0000_0008);   // LEN = 8 cycles (DIRECTED)
        axi_write(32'h0000_0100, 32'h1);           // CH0 enable

        // Observe execution
        repeat (30) @(posedge clk);

        $finish;
    end

endmodule
