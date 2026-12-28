class img_generator;
    mailbox #(img_transaction) gen2drv;

    function new(mailbox #(img_transaction) gen2drv);
        this.gen2drv = gen2drv;
    endfunction

    // Replays the exact RGB image memory used by the existing full-image test.
    task run(input logic [23:0] image_mem [0:307199],
             input bit [1:0] selected_mode,
             input bit [1:0] selected_filter,
             input bit [7:0] threshold);
        img_transaction tr;
        for (int i = 0; i < 307200; i++) begin
            tr = new();
            tr.r = image_mem[i][23:16];
            tr.g = image_mem[i][15:8];
            tr.b = image_mem[i][7:0];
            tr.mode = selected_mode;
            tr.filter_mode = selected_filter;
            tr.threshold = threshold;
            gen2drv.put(tr);
        end
    endtask
endclass
