`uvm_analysis_imp_decl(_out)

`uvm_analysis_imp_decl(_ahb_ip)

`uvm_analysis_imp_decl(_ahb_op)

`uvm_analysis_imp_decl(_qspi)
 
class qspi_subscriber extends uvm_subscriber #(qspi_transaction);
 
  `uvm_component_utils(qspi_subscriber)
 
  uvm_analysis_imp_out #(qspi_transaction,subscriber) out_mon;

  uvm_analysis_imp_ahb_ip #(qspi_transaction,subscriber) ahb_ip;

  uvm_analysis_imp_ahb_op #(qspi_transaction,subscriber) ahb_op;

  uvm_analysis_imp_qspi #(qspi_transaction,subscriber) qspi_mon;
 
  qspi_transaction in_mon_xn;

  qspi_transaction out_mon_xn;

  qspi_transaction ahb_in_mon_xn;

  qspi_transaction ahb_out_mon_xn;

  qspi_transaction qspi_xn;
 
  covergroup apb_input_cg;

    PADDR: coverpoint in_mon_xn.PADDR {

      bins control={8'h04};

      bins opcode={8'h08};

      bins address={8'h0C};

      bins mode={8'h10};

      bins dummy={8'h14};

      bins length={8'h18};

      bins data={8'h1C};

      bins invalid=default;

    }

    PWRITE: coverpoint in_mon_xn.PWRITE {

      bins read_access={0};

      bins write_access={1};

    }

    PSTRB: coverpoint in_mon_xn.PSTRB {

      bins no_bytes={4'b0000};

      bins byte0={4'b0001};

      bins byte1={4'b0010};

      bins byte2={4'b0100};

      bins byte3={4'b1000};

      bins all_bytes={4'b1111};

      bins others=default;

    }

  endgroup
 
  covergroup apb_output_cg;

    PSLVERR: coverpoint out_mon_xn.PSLVERR {

      bins no_error={0};

      bins error={1};

    }

    PRDATA: coverpoint out_mon_xn.PRDATA {

      bins zero_data={32'h00000000};

      bins all_ones={32'hFFFFFFFF};

      bins other_data=default;

    }

  endgroup
 
  covergroup ahb_input_cg;

    HTRANS: coverpoint ahb_in_mon_xn.HTRANS {

      bins idle={2'b00};

      bins busy={2'b01};

      bins nonseq={2'b10};

      bins seq={2'b11};

    }

    HWRITE: coverpoint ahb_in_mon_xn.HWRITE {

      bins read_access={0};

      bins write_access={1};

    }

    HSIZE: coverpoint ahb_in_mon_xn.HSIZE {

      bins byte_transfer={3'd0};

      bins halfword={3'd1};

      bins word={3'd2};

      bins other={[3'd3:3'd7]};

    }

    HBURST: coverpoint ahb_in_mon_xn.HBURST {

      bins single={3'd0};

      bins incr={3'd1};

      bins wrap4={3'd2};

      bins incr4={3'd3};

      bins wrap8={3'd4};

      bins incr8={3'd5};

      bins wrap16={3'd6};

      bins incr16={3'd7};

    }

    XIP: coverpoint ahb_in_mon_xn.xip_en {

      bins disabled={0};

      bins enabled={1};

    }

    TRANSxWRITE: cross HTRANS,HWRITE;

    SIZExWRITE: cross HSIZE,HWRITE;

  endgroup
 
  covergroup ahb_output_cg;

    HRESP: coverpoint ahb_out_mon_xn.HRESP {

      bins okay={2'b00};

      bins error={2'b01};

      bins other={2'b10,2'b11};

    }

    HREADYOUT: coverpoint ahb_out_mon_xn.HREADYOUT {

      bins wait_state={0};

      bins completed={1};

    }

    HRDATA: coverpoint ahb_out_mon_xn.HRDATA {

      bins zero_data={32'h00000000};

      bins all_ones={32'hFFFFFFFF};

      bins other_data=default;

    }

    RESPxREADY: cross HRESP,HREADYOUT;

  endgroup
 
  covergroup qspi_pin_cg;

    SPI_CS: coverpoint qspi_xn.spi_cs_n {

      bins selected={0};

      bins deselected={1};

    }

    IO: coverpoint qspi_xn.Io {

      bins io_values[]={[4'h0:4'hF]};

    }

    CSxIO: cross SPI_CS,IO;

  endgroup
 
  function new(string name="qspi_subscriber",uvm_component parent=null);

    super.new(name,parent);

    apb_input_cg=new();

    apb_output_cg=new();

    ahb_input_cg=new();

    ahb_output_cg=new();

    qspi_pin_cg=new();

  endfunction
 
  function void build_phase(uvm_phase phase);

    super.build_phase(phase);

    out_mon=new("out_mon",this);

    ahb_ip=new("ahb_ip",this);

    ahb_op=new("ahb_op",this);

    qspi_mon=new("qspi_mon",this);

  endfunction
 
  virtual function void write(qspi_transaction t);

    $cast(in_mon_xn,t);

    apb_input_cg.sample();

    `uvm_info(get_name(),"[SUB]: APB INPUT RECEIVED",UVM_HIGH)

  endfunction
 
  function void write_out(qspi_transaction t);

    $cast(out_mon_xn,t);

    apb_output_cg.sample();

    `uvm_info(get_name(),"[SUB]: APB OUTPUT RECEIVED",UVM_HIGH)

  endfunction
 
  function void write_ahb_ip(qspi_transaction t);

    $cast(ahb_in_mon_xn,t);

    ahb_input_cg.sample();

    `uvm_info(get_name(),"[SUB]: AHB INPUT RECEIVED",UVM_HIGH)

  endfunction
 
  function void write_ahb_op(qspi_transaction t);

    $cast(ahb_out_mon_xn,t);

    ahb_output_cg.sample();

    `uvm_info(get_name(),"[SUB]: AHB OUTPUT RECEIVED",UVM_HIGH)

  endfunction
 
  function void write_qspi(qspi_transaction t);

    $cast(qspi_xn,t);

    qspi_pin_cg.sample();

    `uvm_info(get_name(),"[SUB]: QSPI PINS RECEIVED",UVM_HIGH)

  endfunction
 
  function void report_phase(uvm_phase phase);

    super.report_phase(phase);

    `uvm_info(get_name(),$sformatf("APB INPUT COVERAGE = %0.2f%%",apb_input_cg.get_coverage()),UVM_NONE)

    `uvm_info(get_name(),$sformatf("APB OUTPUT COVERAGE = %0.2f%%",apb_output_cg.get_coverage()),UVM_NONE)

    `uvm_info(get_name(),$sformatf("AHB INPUT COVERAGE = %0.2f%%",ahb_input_cg.get_coverage()),UVM_NONE)

    `uvm_info(get_name(),$sformatf("AHB OUTPUT COVERAGE = %0.2f%%",ahb_output_cg.get_coverage()),UVM_NONE)

    `uvm_info(get_name(),$sformatf("QSPI PIN COVERAGE = %0.2f%%",qspi_pin_cg.get_coverage()),UVM_NONE)

  endfunction
 
endclass
 
