module apb_assertions (apb_if apb);

  // 1. Setup → Access
  a_setup_to_access: assert property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSEL && !apb.PENABLE) |-> ##1 (apb.PSEL && apb.PENABLE)
  );
  c_setup_to_access: cover property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSEL && !apb.PENABLE) ##1 (apb.PSEL && apb.PENABLE)
  );

  // 2. PENABLE requires PSEL
  a_penable_requires_psel: assert property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    apb.PENABLE |-> apb.PSEL
  );
  c_penable_requires_psel: cover property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    apb.PENABLE && apb.PSEL
  );

  // 3. PSEL stable during Access
  a_psel_stable_during_access: assert property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSEL && apb.PENABLE) |-> $stable(apb.PSEL)
  );
  c_psel_stable_during_access: cover property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSEL && apb.PENABLE)
  );

  // 4. Address/control stable in Access
  a_ctrl_stable_in_access: assert property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSEL && apb.PENABLE) |-> $stable({apb.PADDR, apb.PWRITE})
  );
  c_ctrl_stable_in_access: cover property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSEL && apb.PENABLE)
  );

  // 5. PWDATA only for WRITE (check only during Access to avoid NBA race)
  a_pwdata_only_for_write: assert property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSEL && apb.PENABLE && !apb.PWRITE) |-> $stable(apb.PWDATA)
  );
  c_pwdata_only_for_write: cover property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSEL && apb.PENABLE && apb.PWRITE)
  );

  // 6. PRDATA only for READ (check only during Access)
  a_prdata_only_for_read: assert property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSEL && apb.PENABLE && apb.PWRITE) |-> $stable(apb.PRDATA)
  );
  c_prdata_only_for_read: cover property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSEL && apb.PENABLE && !apb.PWRITE)
  );

  // 7. Transfer complete when PREADY=1
  a_transfer_complete: assert property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSEL && apb.PENABLE && apb.PREADY) |-> ##1 (!apb.PSEL && !apb.PENABLE)
  );
  c_transfer_complete: cover property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSEL && apb.PENABLE && apb.PREADY)
  );

  // 8. PREADY only in Access
  a_pready_only_in_access: assert property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    apb.PREADY |-> (apb.PSEL && apb.PENABLE)
  );
  c_pready_only_in_access: cover property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PREADY && apb.PSEL && apb.PENABLE)
  );

  // 9. PSLVERR valid only when transfer complete
  a_pslverr_valid: assert property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    apb.PSLVERR |-> (apb.PSEL && apb.PENABLE && apb.PREADY)
  );
  c_pslverr_valid: cover property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSLVERR && apb.PSEL && apb.PENABLE && apb.PREADY)
  );

  // 10. No infinite Access (assumption): PREADY within 1..8 cycles
  a_no_infinite_access: assume property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSEL && apb.PENABLE) |-> ##[1:8] apb.PREADY
  );
  c_no_infinite_access: cover property (
    @(posedge apb.PCLK) disable iff (!apb.PRESETn)
    (apb.PSEL && apb.PENABLE && apb.PREADY)
  );

endmodule
