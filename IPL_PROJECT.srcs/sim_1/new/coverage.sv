
class img_coverage;

    mailbox #(img_transaction) mon2cov;
    int sampled_transactions;

    covergroup image_cg with function sample(
        bit [1:0] mode,
        bit [1:0] filter_mode
    );

        option.per_instance = 1;
        option.goal = 100;

        // Processing mode coverage
        cp_mode: coverpoint mode {
            bins bypass    = {2'b00};
            bins grayscale = {2'b01};
            bins filter    = {2'b10};
        }

        // Filter selection coverage
        cp_filter: coverpoint filter_mode {
            bins gaussian  = {2'b00};
            bins sharpen   = {2'b01};
            bins laplacian = {2'b10};
            bins sobel     = {2'b11};
        }

        // Cross coverage
        mode_filter_cross: cross cp_mode, cp_filter {

            // Filter selection is irrelevant in BYPASS
            ignore_bins bypass_unused =
                binsof(cp_mode) intersect {2'b00} &&
                binsof(cp_filter) intersect {2'b01, 2'b10, 2'b11};

            // Filter selection is irrelevant in GRAYSCALE
            ignore_bins grayscale_unused =
                binsof(cp_mode) intersect {2'b01} &&
                binsof(cp_filter) intersect {2'b01, 2'b10, 2'b11};
        }

    endgroup

    function new(mailbox #(img_transaction) mon2cov);
        this.mon2cov = mon2cov;
        sampled_transactions = 0;
        image_cg = new();
    endfunction

    task run();
        img_transaction tr;

        forever begin
            mon2cov.get(tr);

            image_cg.sample(tr.mode, tr.filter_mode);

            sampled_transactions++;
        end
    endtask

    function void report();

        $display("----------------------------------");
        $display(" FUNCTIONAL COVERAGE REPORT");
        $display("----------------------------------");

        $display("Transactions sampled: %0d",
                 sampled_transactions);

        $display("Mode coverage: %0.2f%%",
                 image_cg.cp_mode.get_coverage());

        $display("Filter coverage: %0.2f%%",
                 image_cg.cp_filter.get_coverage());

        $display("Cross coverage: %0.2f%%",
                 image_cg.mode_filter_cross.get_coverage());

        $display("Overall coverage: %0.2f%%",
                 image_cg.get_coverage());

        $display("----------------------------------");

    endfunction

endclass
