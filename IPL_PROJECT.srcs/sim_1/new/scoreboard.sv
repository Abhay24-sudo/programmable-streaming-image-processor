class img_scoreboard;
    mailbox #(img_transaction) mon2scb;
    int observed_count;
    int expected_count;
    int errors;

    function new(mailbox #(img_transaction) mon2scb);
        this.mon2scb = mon2scb;
        observed_count = 0;
        errors = 0;
    endfunction

    task clear();
        observed_count = 0;
    endtask

    task run();
        img_transaction tr;
        forever begin
            mon2scb.get(tr);
            if (tr.observed_valid)
                observed_count++;
        end
    endtask

    task check(input int expected);
        // Allow the DUT pipeline and monitor to drain before checking.
        repeat (5) #10;
        expected_count = expected;
        if (observed_count != expected_count) begin
            errors++;
            $display("[SCOREBOARD] FAIL: expected %0d outputs, received %0d",
                     expected_count, observed_count);
        end else begin
            $display("[SCOREBOARD] PASS: %0d output pixels", observed_count);
        end
    endtask
endclass
