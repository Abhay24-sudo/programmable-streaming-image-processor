class img_monitor;
    virtual img_if vif;
    mailbox #(img_transaction) mon2scb;
    mailbox #(img_transaction) mon2cov;

    function new(virtual img_if vif,
                 mailbox #(img_transaction) mon2scb,
                 mailbox #(img_transaction) mon2cov);
        this.vif = vif;
        this.mon2scb = mon2scb;
        this.mon2cov = mon2cov;
    endfunction

    task run();
        img_transaction tr;
        forever begin
            @(vif.mon_cb);
            if (!vif.mon_cb.rst && vif.mon_cb.valid_out) begin
                tr = new();
                tr.observed_valid = vif.mon_cb.valid_out;
                tr.observed_pixel = vif.mon_cb.pixel_out;
                tr.mode = vif.mon_cb.mode;
                tr.filter_mode = vif.mon_cb.filter_mode;
                mon2scb.put(tr);
            end
            if (!vif.mon_cb.rst && vif.mon_cb.valid_in) begin
                tr = new();
                tr.mode = vif.mon_cb.mode;
                tr.filter_mode = vif.mon_cb.filter_mode;
                mon2cov.put(tr);
            end
        end
    endtask
endclass
