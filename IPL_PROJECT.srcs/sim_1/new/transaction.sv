class img_transaction;
    rand bit [7:0] r, g, b;
    bit [1:0] mode;
    bit [1:0] filter_mode;
    bit [7:0] threshold;
    bit [23:0] observed_pixel;
    bit observed_valid;

    function img_transaction copy();
        img_transaction t = new();
        t.r = r; t.g = g; t.b = b;
        t.mode = mode; t.filter_mode = filter_mode;
        t.threshold = threshold;
        t.observed_pixel = observed_pixel;
        t.observed_valid = observed_valid;
        return t;
    endfunction
endclass
