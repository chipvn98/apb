module apb_coverage (apb_if apb);

  covergroup apb_cg @(posedge apb.PCLK);
    option.per_instance = 1;

    cp_phase: coverpoint {apb.PSEL, apb.PENABLE} {
      bins setup  = {2'b10};
      bins access = {2'b11};
    }

    cp_write: coverpoint apb.PWRITE {
      bins read  = {0};
      bins write = {1};
    }

    cp_ready: coverpoint apb.PREADY {
      bins ready    = {1};
      bins notready = {0};
    }

    cp_error: coverpoint apb.PSLVERR {
      bins err  = {1};
      bins ok   = {0};
    }

    cross_phase_rw: cross cp_phase, cp_write;
  endgroup

  apb_cg cg = new();

endmodule
