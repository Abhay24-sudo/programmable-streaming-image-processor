class img_driver;
    virtual img_if vif;
    mailbox #(img_transaction) gen2drv;
    int driven_count;

    function new(virtual img_if vif,
                 mailbox #(img_transaction) gen2drv);
        this.vif = vif;
        this.gen2drv = gen2drv;
        driven_count = 0;
    endfunction

    task reset_dut();
        driven_count = 0;

        @(vif.drv_cb);
        vif.drv_cb.rst <= 1'b1;
        vif.drv_cb.valid_in <= 1'b0;
        vif.drv_cb.mode <= 2'b00;
        vif.drv_cb.filter_mode <= 2'b00;
        vif.drv_cb.sobel_threshold <= 8'd160;

        vif.drv_cb.R <= 0;
        vif.drv_cb.G <= 0;
        vif.drv_cb.B <= 0;

        repeat (3) @(vif.drv_cb);

        vif.drv_cb.rst <= 1'b0;
    endtask

    task run();
        img_transaction tr;

        forever begin
            gen2drv.get(tr);

            @(vif.drv_cb);

            vif.drv_cb.mode <= tr.mode;
            vif.drv_cb.filter_mode <= tr.filter_mode;
            vif.drv_cb.sobel_threshold <= tr.threshold;

            vif.drv_cb.R <= tr.r;
            vif.drv_cb.G <= tr.g;
            vif.drv_cb.B <= tr.b;

            vif.drv_cb.valid_in <= 1'b1;

            driven_count++;
        end
    endtask

    task stop();
        @(vif.drv_cb);

        vif.drv_cb.valid_in <= 1'b0;

        vif.drv_cb.R <= 0;
        vif.drv_cb.G <= 0;
        vif.drv_cb.B <= 0;
    endtask

endclass
