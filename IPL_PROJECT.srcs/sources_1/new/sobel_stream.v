`timescale 1ns / 1ps

module sobel_stream #(
    parameter IMG_WIDTH = 128
)(
    input wire clk,
    input wire rst,
    input wire pixel_valid,
    input wire [7:0] pixel_in,
    input wire [7:0] threshold,

    output wire edge_valid,
    output wire [7:0] edge_pixel
);

    wire window_valid;

    wire [7:0] p00, p01, p02;
    wire [7:0] p10, p11, p12;
    wire [7:0] p20, p21, p22;

    // Generate 3x3 pixel windows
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

    // Apply programmable Sobel edge detection
    sobel_operator sobel (
        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),
        .threshold(threshold),
        .edge_pixel(edge_pixel)
    );

    assign edge_valid = window_valid;

endmodule
