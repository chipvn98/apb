module apb_stimulus (apb_if apb);

  typedef enum {READ, WRITE} trans_t;

  task automatic apb_transaction(trans_t kind, bit [31:0] addr, bit [31:0] data,
                                 int delay_cycles = 0, bit slverr = 0);
    // Setup phase
    @(posedge apb.PCLK);
    apb.PSEL   <= 1;
    apb.PADDR  <= addr;
    apb.PWRITE <= (kind == WRITE);
    if (kind == WRITE) apb.PWDATA <= data;

    // Access phase
    @(posedge apb.PCLK);
    apb.PENABLE <= 1;

    // Wait with optional delay (keep ≤7 to satisfy assumption 1..8)
    repeat (delay_cycles) @(posedge apb.PCLK);

    // Ready + optional error
    apb.PREADY  <= 1;
    apb.PSLVERR <= slverr;
    if (kind == READ) apb.PRDATA <= data;

    // Complete transfer next cycle
    @(posedge apb.PCLK);
    apb.PSEL    <= 0;
    apb.PENABLE <= 0;
    apb.PREADY  <= 0;
    apb.PSLVERR <= 0;
  endtask

  initial begin
    // Reset init
    apb.PSEL    = 0;
    apb.PENABLE = 0;
    apb.PWRITE  = 0;
    apb.PADDR   = 0;
    apb.PWDATA  = 0;
    apb.PRDATA  = 0;
    apb.PREADY  = 0;
    apb.PSLVERR = 0;

    // Transactions to hit all coverage
    apb_transaction(WRITE, 32'h1000, 32'hDEAD_BEEF, 0, 0);
    apb_transaction(READ,  32'h2000, 32'hCAFE_BABE, 3, 0);
    apb_transaction(WRITE, 32'h3000, 32'h1234_5678, 1, 1);
    apb_transaction(READ,  32'h4000, 32'hFACE_C0DE, 5, 1);
    apb_transaction(WRITE, 32'h5000, 32'hAAAA_BBBB, 7, 0); // ≤7 to satisfy assumption
    apb_transaction(READ,  32'h6000, 32'h1111_2222, 0, 0);

    // End simulation so coverage can be saved
 //   #20 $finish;
  end

endmodule
