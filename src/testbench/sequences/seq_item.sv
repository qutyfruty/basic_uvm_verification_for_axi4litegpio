// Basic sequence item (transaction)

class seq_item extends uvm_sequence_item;
  `uvm_object_utils(seq_item)

  // TODO (done): Declare transaction fields, e.g. addr, data, op, etc.
  rand logic [31:0] addr;
  rand logic [31:0] data;
  rand logic        write; // 1 - write, 0 - read
  logic [1:0] resp; // important pt monitorizare sa fie logic

  // == compara doar 1 si 0, ca sa comparam x si z trb ===

  // TODO (done): Add constraints for valid transactions
  constraint c_default { 
    addr inside { 32'h0000_0000, 32'h0000_0004 }; 
  }

  virtual function print();
    `uvm_info(get_type_name(), $sformatf("Seq Item with address: %h, data: %h, is_write: %b", addr, data, write), UVM_NONE)
  endfunction

  function new(string name = "seq_item");
    super.new(name);
  endfunction

  // TODO (done): Implement do_copy if custom deep copy is needed
  virtual function void do_copy(uvm_object rhs);
    seq_item rhs_; if(!$cast(rhs_, rhs)) `uvm_fatal(get_name(), "cast failed")
    super.do_copy(rhs);
    addr = rhs_.addr;
    data = rhs_.data;
    write = rhs_.write;
  endfunction

  // TODO (done): Implement do_compare for scoreboarding if needed
  virtual function bit do_compare(uvm_object rhs, uvm_comparer comparer);
    seq_item rhs_; if(!$cast(rhs_, rhs)) return 0;
    do_compare = super.do_compare(rhs, comparer);
    do_compare &= (this.addr  == rhs_.addr);
    do_compare &= (this.data  == rhs_.data);
    do_compare &= (this.write == rhs_.write);
    do_compare &= (this.resp == rhs_.resp);
  endfunction

  // Optional: pretty printing
  function string convert2string();
    // TODO (done): customize as needed
    return $sformatf("addr=0x%0h data=0x%0h write=%b", 
                     addr, data, write);
  endfunction
endclass : seq_item

