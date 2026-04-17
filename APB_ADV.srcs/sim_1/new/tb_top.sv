`timescale 1ns/1ps

import apb_pkg::*;

module tb_top;

  logic PCLK;

  initial PCLK = 0;
  always #5 PCLK = ~PCLK;

  apb_if vif(PCLK);

  apb_design dut (
    .PCLK(PCLK),
    .PRESETn(vif.PRESETn),
    .PSEL(vif.PSEL),
    .PENABLE(vif.PENABLE),
    .PWRITE(vif.PWRITE),
    .PADDR(vif.PADDR),
    .PWDATA(vif.PWDATA),
    .PRDATA(vif.PRDATA),
    .PREADY(vif.PREADY)
  );

  mailbox gen2drv = new();
  mailbox mon2scb = new();

  generator gen;
  driver drv;
  monitor mon;
  scoreboard scb;

  initial begin
    vif.PRESETn = 0;
    vif.PSEL = 0;
    vif.PENABLE = 0;
    vif.PWRITE = 0;

    @(posedge PCLK);
    vif.PRESETn = 1;
    gen = new(gen2drv);
    drv = new(gen2drv, vif);
    mon = new(mon2scb, vif);
    scb = new(mon2scb);

    fork
      gen.run();
      drv.run();
      mon.run();
      scb.run();
    join_none

    #500 $finish;
  end

endmodule