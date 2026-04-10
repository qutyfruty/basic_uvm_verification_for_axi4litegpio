// Generic bus-like interface template with clocking and modports
`timescale 1ns/1ps

interface my_if(
);
  // TODO (done): Customize signal list for your DUT protocol

  //----------------------------------------------------------------
  // AXI4-Lite Signals
  //----------------------------------------------------------------
  
  // --- Clock and Reset ---
  logic         s_axi_aclk;
  logic         s_axi_aresetn;

  // --- Write Address Channel ---
  logic [8:0]   s_axi_awaddr;
  logic         s_axi_awvalid;
  logic         s_axi_awready;
  
  // --- Write Data Channel ---
  logic [31:0]  s_axi_wdata;
  logic [3:0]   s_axi_wstrb;
  logic         s_axi_wvalid;
  logic         s_axi_wready;
  
  // --- Write Response Channel ---
  logic [1:0]   s_axi_bresp;
  logic         s_axi_bvalid;
  logic         s_axi_bready;
  
  // --- Read Address Channel ---
  logic [8:0]   s_axi_araddr;
  logic         s_axi_arvalid;
  logic         s_axi_arready;
  
  // --- Read Data/Response Channel ---
  logic [31:0]  s_axi_rdata;
  logic [1:0]   s_axi_rresp;
  logic         s_axi_rvalid;
  logic         s_axi_rready;

  //----------------------------------------------------------------
  // Interrupt Signal
  //----------------------------------------------------------------
  logic         ip2intc_irpt;

  //----------------------------------------------------------------
  // GPIO Channel 1 Signals
  //----------------------------------------------------------------
  logic [31:0]  gpio_io_i;
  logic [31:0]  gpio_io_o;
  logic [31:0]  gpio_io_t;

  //----------------------------------------------------------------
  // GPIO Channel 2 Signals
  //----------------------------------------------------------------
  logic [31:0]  gpio2_io_i;
  logic [31:0]  gpio2_io_o;
  logic [31:0]  gpio2_io_t;

  // Simple interface without clocking blocks or modports.

  // Synchronous reset default
  // TODO: Adjust reset behavior to match DUT
  // property p_reset_defaults;
  //   @(posedge clk) !rst_n |-> (!valid && !write);
  // endproperty
  // a_reset_defaults: assert property (p_reset_defaults);

  // No modports used in the simplified template.

endinterface : my_if
