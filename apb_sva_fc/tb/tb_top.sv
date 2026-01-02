module tb_top;

  logic PCLK;
  logic PRESETn;

  initial begin
    PCLK = 0;
    forever #5 PCLK = ~PCLK;
  end

  initial begin
    PRESETn = 0;
    #20 PRESETn = 1;
  end

  apb_if apb (PCLK, PRESETn);

  apb_assertions u_assertions (apb);
  apb_coverage   u_coverage   (apb);
  apb_stimulus   u_stimulus   (apb);

  initial begin
    $display("=== Simulation started at %0t ===", $time);
  end

  final begin
    $display("=== Simulation ended at %0t ===", $time);
  end

endmodule
