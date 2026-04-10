// Driver: pulls seq_item from sequencer and drives DUT interface

class my_driver extends uvm_driver #(seq_item);
  `uvm_component_utils(my_driver) // inregistreaza clasa

  // TODO: Add virtual interface handle(s) to drive DUT pins
  virtual my_if vif;

  function new(string name, uvm_component parent); // se numeste constructor
    super.new(name, parent);
  endfunction

  // Get interface via config DB
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual my_if)::get(this, "", "vif", vif)) // ia pointeru interfetei si il conecteaza la al nostru
      `uvm_fatal(get_type_name(), "virtual interface not set for driver")
  endfunction

// super. cheama din clasa mama, care e uvm_phase
  virtual task run_phase(uvm_phase phase); // DE PUS MAI MULTE MESAJE
    super.run_phase(phase);
    // Initializare pini
    vif.s_axi_awvalid = 0;
    vif.s_axi_wvalid  = 0;
    vif.s_axi_bready  = 0;
    vif.s_axi_arvalid = 0;
    vif.s_axi_rready  = 0;

    forever begin
      seq_item req; // request
      seq_item rsp; // response
      seq_item_port.get_next_item(req); // e populat de la sequencer

      `uvm_info("DRV", $sformatf("START %s: Addr=%h", req.write ? "WRITE" : "READ", req.addr), UVM_LOW)

      req.print();
      wait(vif.s_axi_aresetn == 1);
      @(posedge vif.s_axi_aclk); 

      rsp = seq_item::type_id::create("rsp"); // tre sa il cream noi
      rsp.set_id_info(req);

      // TODO (done): Drive DUT using req fields via vif
      // --- WRITE TRANSACTION ---
      if(req.write==1) begin 
        @(posedge vif.s_axi_aclk);
        vif.s_axi_awaddr  <= req.addr;
        vif.s_axi_awvalid <= 1'b1;
        vif.s_axi_wdata   <= req.data;
        vif.s_axi_wstrb   <= 4'hF; // write strobe, datele din cei 4 bytes sunt valide
        vif.s_axi_wvalid  <= 1'b1;
        vif.s_axi_bready  <= 1'b1; 

        fork // lansate simultan
          begin // confrimarea adresei
            wait(vif.s_axi_awready === 1'b1);
            @(posedge vif.s_axi_aclk);
            vif.s_axi_awvalid <= 1'b0;
          end
          begin // confirmarea datelor
            wait(vif.s_axi_wready === 1'b1);
            @(posedge vif.s_axi_aclk);
            vif.s_axi_wvalid <= 1'b0;
          end
        join // asteapta toate
        
        // confirmarea ca scrierea s-a terminat cu succes
        while (vif.s_axi_bvalid !== 1'b1) begin
          @(posedge vif.s_axi_aclk);
        end
        rsp.resp = vif.s_axi_bresp; // field resp

        vif.s_axi_bready  <= 1'b0; 
        `uvm_info("DRV", "WRITE DONE", UVM_LOW)
      end
      // --- READ TRANSACTION ---
      else begin
        @(posedge vif.s_axi_aclk);
        vif.s_axi_araddr  <= req.addr;
        vif.s_axi_arvalid <= 1'b1;
        vif.s_axi_rready  <= 1'b1;

        do begin
          @(posedge vif.s_axi_aclk);
        end while (vif.s_axi_arready !== 1'b1);
        vif.s_axi_arvalid <= 1'b0;

        while (vif.s_axi_rvalid !== 1'b1) begin
          @(posedge vif.s_axi_aclk);
        end
        rsp.data = vif.s_axi_rdata;
        rsp.resp = vif.s_axi_rresp; 
        vif.s_axi_rready <= 1'b0;
        `uvm_info("DRV", "READ DONE", UVM_LOW)
      end

      seq_item_port.item_done();
      
    end
  endtask : run_phase
endclass : my_driver
