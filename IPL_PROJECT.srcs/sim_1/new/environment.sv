class img_environment;

    virtual img_if vif;

    mailbox #(img_transaction) gen2drv;
    mailbox #(img_transaction) mon2scb;
    mailbox #(img_transaction) mon2cov;

    img_generator generator;
    img_driver driver;
    img_monitor monitor;
    img_scoreboard scoreboard;
    img_coverage coverage;

    function new(virtual img_if vif);

        this.vif = vif;

        gen2drv = new();
        mon2scb = new();
        mon2cov = new();

        generator = new(gen2drv);
        driver = new(vif, gen2drv);
        monitor = new(vif, mon2scb, mon2cov);
        scoreboard = new(mon2scb);
        coverage = new(mon2cov);

    endfunction

    task start();

        fork
            driver.run();
            monitor.run();
            scoreboard.run();
            coverage.run();
        join_none

    endtask

    task reset();

        driver.reset_dut();

    endtask

    task run_image(
        input logic [23:0] image_mem [0:307199],
        input bit [1:0] selected_mode,
        input bit [1:0] selected_filter,
        input bit [7:0] threshold,
        input int expected_outputs
    );

        scoreboard.clear();
        driver.driven_count = 0;

        $display("[ENV] Generating 307200 image-pixel transactions...");

        generator.run(
            image_mem,
            selected_mode,
            selected_filter,
            threshold
        );

        // Wait until every transaction is driven.
        wait (driver.driven_count == 307200);

        $display("[ENV] Driver completed all %0d input pixels.",
                 driver.driven_count);

        // Stop input and allow pipeline to drain.
        driver.stop();

        repeat (30) @(vif.drv_cb);

        scoreboard.check(expected_outputs);

    endtask

    function void report();

        coverage.report();

        $display("[SCOREBOARD] Total failed checks: %0d",
                 scoreboard.errors);

    endfunction

endclass
