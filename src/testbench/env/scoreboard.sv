// Scoreboard: receives observed transactions and checks vs expected

class scoreboard extends uvm_component;
  `uvm_component_utils(scoreboard)

  // Analysis export to connect from monitor
  uvm_analysis_imp #(seq_item, scoreboard) analysis_export; // imp - implementation, transvel level modeling - conexiune standardizata componente uvm

  // TODO (done): Add reference model / predictor / expected queues
  bit [31:0] ref_gpio_data;
  bit [31:0] ref_gpio_tri;

  seq_item tr_cached;

  covergroup cg_gpio_ops;
    cp_addr: coverpoint tr_cached.addr {
      bins DATA = {32'h0000_0000};
      bins TRI  = {32'h0000_0004};
    }
    cp_op: coverpoint tr_cached.write {
      bins READ = {0};
      bins WRITE = {1};
    }
    cp_data: coverpoint tr_cached.data {
      bins ALL_ZEROS = {32'h0000_0000}; 
      bins ALL_ONES  = {32'hFFFF_FFFF}; 
      // Checkerboard patterns
      bins ALT_55    = {32'h5555_5555}; // 0101...
      bins ALT_AA    = {32'hAAAA_AAAA}; // 1010...
    
      bins OTHERS    = default; 
    }
    cross_addr_data: cross cp_addr, cp_data;
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ref_gpio_data = 32'h0000_0000; // C_DOUT_DEFAULT
    ref_gpio_tri  = 32'hFFFF_FFFF; // C_TRI_DEFAULT
    cg_gpio_ops = new();
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    analysis_export = new("analysis_export", this);
  endfunction 

  // write() gets called by the monitor via analysis_port
  virtual function void write(seq_item tr);
    // TODO (done): Compare t against expected model; track pass/fail
    `uvm_info("SCB", $sformatf("Tranzactie primita: Write=%b Addr=%h Data=%h", 
                               tr.write, tr.addr, tr.data), UVM_LOW)
    tr_cached = tr;                            
    
    if ($isunknown(tr.write)) begin
      `uvm_error("SCB_XZ", "Control Error: Semnalul 'WRITE' este X sau Z!")
      return; // Nu putem procesa tranzacția
    end

    if ($isunknown(tr.addr)) begin
      `uvm_error("SCB_XZ", $sformatf("Address Error: Adresa contine X/Z! Addr=%h", tr.addr))
    end

    if ($isunknown(tr.data)) begin
      if (tr.write) 
        `uvm_error("SCB_XZ", $sformatf("Write Data Error: Se incearca scrierea de X/Z! Data=%h", tr.data))
      else 
        `uvm_error("SCB_XZ", $sformatf("Read Data Error: DUT-ul a returnat X/Z! Data=%h", tr.data))
    end

    cg_gpio_ops.sample();
    
    if(tr.write == 1) begin
      if (tr.resp != 2'b00) begin
        `uvm_error("SCB_MISMATCH", $sformatf("Write Error Response! Expected: 00, Got: %h", tr.resp))
      end
      case (tr.addr)
        32'h0000_0000: ref_gpio_data = tr.data; // Update GPIO_DATA
        32'h0000_0004: ref_gpio_tri  = tr.data; // Update GPIO_TRI
        default:       `uvm_warning("SCB_Warning", "Scriere la o adresa necunoscuta/neimplementata")
      endcase
      `uvm_info("SCB_PASS", $sformatf("Model actualizat: GPIO_DATA=%h, GPIO_TRI=%h", ref_gpio_data, ref_gpio_tri), UVM_LOW)
    end

    else begin
      bit [31:0] expected_data;
      bit        addr_valid = 1;
      case (tr.addr)
        32'h0000_0004: expected_data = ref_gpio_tri;

        32'h0000_0000: begin
          // Iterăm prin fiecare bit pentru a calcula valoarea așteptată
          for (int i = 0; i < 32; i++) begin
            if (ref_gpio_tri[i] == 1'b1) begin
              // CAZ INPUT: Pinul este configurat ca intrare.
              // am legat 'gpio_io_i' la 0 in Top => AȘTEPTĂM 0.
              expected_data[i] = 1'b0; 
            end else begin
              // CAZ OUTPUT: Pinul este configurat ca ieșire.
              // întoarce valoarea din registrul intern (ce am scris anterior).
              expected_data[i] = ref_gpio_data[i];
            end
          end
        end
        default: begin
          addr_valid = 0;
          `uvm_warning("SCB_Warning", "Citire de la adresa necunoscuta")
        end
      endcase
      if (addr_valid) begin
        if (tr.data !== expected_data) begin
          `uvm_error("SCB_MISMATCH", $sformatf("Eroare la Adresa %h! Asteptat: %h, Primit: %h", 
                                               tr.addr, expected_data, tr.data))
        end else begin
          `uvm_info("SCB_PASS", $sformatf("Citire Corecta la Adresa %h: %h", tr.addr, tr.data), UVM_MEDIUM)
        end
      end
    end
  endfunction
endclass : scoreboard

