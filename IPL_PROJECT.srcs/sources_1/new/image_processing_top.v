
`timescale 1ns / 1ps

module image_processing_top #(
    parameter IMG_WIDTH = 640
)(
    input wire clk,
    input wire rst,
    input wire valid_in,

    input wire [1:0] mode,
    input wire [1:0] filter_mode,
    input wire [7:0] sobel_threshold,

    input wire [7:0] R,
    input wire [7:0] G,
    input wire [7:0] B,

    output reg [23:0] pixel_out,
    output wire valid_out
);

    localparam BYPASS    = 2'b00;
    localparam GRAYSCALE = 2'b01;
    localparam FILTER    = 2'b10;

    wire [7:0] gray_pixel;
    wire gray_valid;

    wire [7:0] filter_pixel;
    wire filter_valid;

    reg [23:0] rgb_reg;
    reg bypass_valid;

    // RGB to grayscale conversion
    grayscale_stream grayscale_unit (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),

        .R(R),
        .G(G),
        .B(B),

        .Gray(gray_pixel),
        .valid_out(gray_valid)
    );

    // Multi-filter streaming processor
    filter_stream #(
        .IMG_WIDTH(IMG_WIDTH)
    ) filter_unit (
        .clk(clk),
        .rst(rst),

        .pixel_valid(gray_valid),
        .pixel_in(gray_pixel),

        .filter_mode(filter_mode),
        .threshold(sobel_threshold),

        .filter_valid(filter_valid),
        .filter_pixel(filter_pixel)
    );

    // Register original RGB input for bypass
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rgb_reg <= 24'd0;
            bypass_valid <= 1'b0;
        end
        else begin
            bypass_valid <= valid_in;

            if (valid_in)
                rgb_reg <= {R, G, B};
        end
    end

    // Output selection
    always @(*) begin
        pixel_out = 24'd0;

        case (mode)
            BYPASS:
                pixel_out = rgb_reg;

            GRAYSCALE:
                pixel_out = {
                    gray_pixel,
                    gray_pixel,
                    gray_pixel
                };

            FILTER:
                pixel_out = {
                    filter_pixel,
                    filter_pixel,
                    filter_pixel
                };

            default:
                pixel_out = 24'd0;
        endcase
    end

    // Valid output selection
    assign valid_out =
        (mode == BYPASS)    ? bypass_valid :
        (mode == GRAYSCALE) ? gray_valid :
        (mode == FILTER)    ? filter_valid :
        1'b0;

endmodule
