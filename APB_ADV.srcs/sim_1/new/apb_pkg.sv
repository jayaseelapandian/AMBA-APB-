package apb_pkg;

  class apb_tx;

    rand bit [7:0] addr;
    rand bit [7:0] data;
    rand bit write;

    bit [7:0] rdata;

    constraint c1 {
      addr < 20;
    }

    function void display(string name);
      $display("[%s] addr=%0d data=%0d write=%0d rdata=%0d",
                name, addr, data, write, rdata);
    endfunction

  endclass

  class generator;

    mailbox gen2drv;
    apb_tx tx;

    function new(mailbox gen2drv);
      this.gen2drv = gen2drv;
    endfunction

    task run();
      repeat(10) begin
        tx = new();

        if (!tx.randomize())
          $fatal("Randomization failed");

        tx.display("GEN");
        gen2drv.put(tx);
      end
    endtask

  endclass

  class driver;

    mailbox gen2drv;
    virtual apb_if vif;
    apb_tx tx;

    function new(mailbox gen2drv, virtual apb_if vif);
      this.gen2drv = gen2drv;
      this.vif = vif;
    endfunction

    task run();
      forever begin
        gen2drv.get(tx);

        @(posedge vif.PCLK);
        vif.PSEL    = 1;
        vif.PENABLE = 0;
        vif.PWRITE  = tx.write;
        vif.PADDR   = tx.addr;
        vif.PWDATA  = tx.data;

        @(posedge vif.PCLK);
        vif.PENABLE = 1;

        @(posedge vif.PCLK);
        vif.PSEL    = 0;
        vif.PENABLE = 0;

        tx.display("DRV");
      end
    endtask

  endclass

  class monitor;

    mailbox mon2scb;
    virtual apb_if vif;
    apb_tx tx;

    function new(mailbox mon2scb, virtual apb_if vif);
      this.mon2scb = mon2scb;
      this.vif = vif;
    endfunction

    task run();
      forever begin
        @(posedge vif.PCLK);

        if (vif.PSEL && vif.PENABLE) begin
          tx = new();
          tx.addr  = vif.PADDR;
          tx.data  = vif.PWDATA;
          tx.write = vif.PWRITE;
          tx.rdata = vif.PRDATA;

          tx.display("MON");
          mon2scb.put(tx);
        end
      end
    endtask

  endclass

  class scoreboard;

    mailbox mon2scb;
    apb_tx tx;

    bit [7:0] mem [0:255];

    function new(mailbox mon2scb);
      this.mon2scb = mon2scb;
    endfunction

    task run();
      forever begin
        mon2scb.get(tx);

        if (tx.write) begin
          mem[tx.addr] = tx.data;
          $display("SCB: WRITE OK");
        end
        else begin
          if (mem[tx.addr] == tx.rdata)
            $display("SCB: READ PASS");
          else
            $display("SCB: READ FAIL ❌");
        end

        tx.display("SCB");
      end
    endtask

  endclass

endpackage