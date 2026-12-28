`timescale 1ns/1ps
interface img_if(input logic clk);
    logic rst;
    logic valid_in;
    logic [1:0] mode;
    logic [1:0] filter_mode;
    logic [7:0] sobel_threshold;
    logic [7:0] R, G, B;
    logic [23:0] pixel_out;
    logic valid_out;

    clocking drv_cb @(negedge clk);
        output rst, valid_in, mode, filter_mode, sobel_threshold, R, G, B;
    endclocking

    clocking mon_cb @(posedge clk);
        input rst, valid_in, mode, filter_mode, R, G, B;
        input pixel_out, valid_out;
    endclocking
endinterface
