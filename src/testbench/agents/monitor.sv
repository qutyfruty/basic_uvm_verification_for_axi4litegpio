// Monitor: samples DUT interface and publishes transactions via analysis_port

class my_monitor extends uvm_component;
  `uvm_component_utils(my_monitor)

  // TODO (done): Add virtual interface handle(s) to observe DUT pins
  virtual my_if vif;

  uvm_analysis_port #(seq_item) ap; // modul prin care transferam pachete la scoreboard

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db#(virtual my_if)::get(this, "", "vif", vif))
      `uvm_fatal(get_type_name(), "virtual interface not set for monitor")
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    fork
      monitor_write();
      monitor_read();
    join
  endtask : run_phase

  virtual task monitor_write();
    forever begin
      seq_item tr = seq_item::type_id::create("tr"); // tr - tranzactie
      
      do begin
        @(posedge vif.s_axi_aclk);
      end while (!(vif.s_axi_awvalid === 1'b1 && vif.s_axi_awready === 1'b1));
      tr.write = 1;
      tr.addr = vif.s_axi_awaddr;
      `uvm_info("MON_WRITE", $sformatf("Write Detectat: Addr=0x%0h", tr.addr), UVM_LOW)

      while (!(vif.s_axi_wvalid === 1'b1 && vif.s_axi_wready === 1'b1)) begin
        @(posedge vif.s_axi_aclk);
      end
      tr.data = vif.s_axi_wdata;

      while (!(vif.s_axi_bvalid === 1'b1 && vif.s_axi_bready === 1'b1)) begin
        @(posedge vif.s_axi_aclk);
      end
      tr.resp = vif.s_axi_bresp;

      `uvm_info("MON_WRITE", $sformatf("Write Complet: Addr=0x%0h Data=0x%0h Resp=0x%0h", 
                                      tr.addr, tr.data, tr.resp), UVM_LOW)
      ap.write(tr); // trimitem prin port
    end
  endtask : monitor_write

   virtual task monitor_read();
    forever begin
      seq_item tr = seq_item::type_id::create("tr"); // tr - tranzactie
      
      do begin
        @(posedge vif.s_axi_aclk);
      end while (!(vif.s_axi_arvalid === 1'b1 && vif.s_axi_arready === 1'b1));
      tr.write = 0;
      tr.addr = vif.s_axi_araddr;
      `uvm_info("MON_READ", $sformatf("Read Detectat: Addr=0x%0h", tr.addr), UVM_LOW)
      
      while (!(vif.s_axi_rvalid === 1'b1 && vif.s_axi_rready === 1'b1)) begin
        @(posedge vif.s_axi_aclk);
      end
      tr.data = vif.s_axi_rdata;
      tr.resp = vif.s_axi_rresp;

      `uvm_info("MON_READ", $sformatf("Read Complet: Addr=0x%0h Data=0x%0h Resp=0x%0h", 
                                      tr.addr, tr.data, tr.resp), UVM_LOW)
      ap.write(tr); // trimitem prin port
    end
  endtask : monitor_read

endclass : my_monitor
