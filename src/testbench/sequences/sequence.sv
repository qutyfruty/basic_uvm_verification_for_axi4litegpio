// Basic example sequence that produces seq_item transactions

class basic_sequence extends uvm_sequence #(seq_item);
  `uvm_object_utils(basic_sequence)

  // TODO (done): Parameterize with knobs (num_items, randomization control, etc.)
  int unsigned num_items = 10;

  rand bit [31:0] addr;
  rand bit [31:0] data;
  rand bit        write; // 1 - write, 0 - read

  // datele care nu sunt random nu pot avea constraint
  constraint c_default { 
    addr inside {  // presupunem ca e doar single channel, fara intreruperi
      32'h0000_0000, // GPIO_DATA
      32'h0000_0004  // GPIO_TRI
    };  
  }

  function new(string name = "basic_sequence");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), $sformatf("Starting sequence with %0d items", num_items), UVM_NONE)

    repeat (num_items) begin
      // randomizam variabilele locale
      if (!this.randomize()) `uvm_error(get_type_name(), "Sequence randomization failed")

      req = seq_item::type_id::create("req");
      // TODO (done): Randomize or fill fields as needed

      start_item(req);
      // randomizam cu datele locale
      if (!req.randomize() with {
          addr  == local::addr; // local face referire la cel din interiorul secventei
          data  == local::data; // daca erau diferite denumirile nu era nev de local
          write == local::write;
          // resp == 1; de testat
      }) `uvm_error(get_type_name(), "Item randomization failed");

      // TODO: Optionally set fields before finish_item
      finish_item(req);
    end
  endtask : body
endclass : basic_sequence
