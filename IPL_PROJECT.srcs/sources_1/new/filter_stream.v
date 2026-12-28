
`timescale 1ns / 1ps

module filter_stream #(
    parameter IMG_WIDTH = 640
)(
    input wire clk,
    input wire rst,

    input wire pixel_valid,
    input wire [7:0] pixel_in,

    input wire [1:0] filter_mode,
    input wire [7:0] threshold,

    output wire filter_valid,
    output wire [7:0] filter_pixel
);

    wire window_valid;

    wire [7:0] p00, p01, p02;
    wire [7:0] p10, p11, p12;
    wire [7:0] p20, p21, p22;

    // 3x3 sliding window generator
    line_buffer_3x3 #(
        .IMG_WIDTH(IMG_WIDTH)
    ) line_buffer (
        .clk(clk),
        .rst(rst),

        .pixel_valid(pixel_valid),
        .pixel_in(pixel_in),

        .window_valid(window_valid),

        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22)
    );

    // Pipelined convolution engine
    convolution_engine convolution_unit (
        .clk(clk),
        .rst(rst),

        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),

        .filter_mode(filter_mode),
        .threshold(threshold),

        .valid_in(window_valid),

        .pixel_out(filter_pixel),
        .valid_out(filter_valid)
    );

endmodule
