
`timescale 1ns / 1ps

module line_buffer_3x3 #(
    parameter IMG_WIDTH = 640
)(
    input wire clk,
    input wire rst,
    input wire pixel_valid,
    input wire [7:0] pixel_in,

    output reg window_valid,

    output reg [7:0] p00, p01, p02,
    output reg [7:0] p10, p11, p12,
    output reg [7:0] p20, p21, p22
);

    // Two synchronous-read line memories
    reg [7:0] linebuf1 [0:IMG_WIDTH-1];
    reg [7:0] linebuf2 [0:IMG_WIDTH-1];

    reg [7:0] linebuf1_data;
    reg [7:0] linebuf2_data;

    // Pixel position counters
    reg [15:0] row_count, col_count;

    // One-cycle input pipeline
    reg delayed_valid;
    reg [15:0] delayed_row, delayed_col;
    reg [7:0] delayed_pixel;

    // Horizontal shift registers
    reg [7:0] top_left, top_mid;
    reg [7:0] mid_left, mid_mid;
    reg [7:0] bot_left, bot_mid;

    // Synchronous memory reads
    always @(posedge clk) begin
        if (pixel_valid) begin
            linebuf1_data <= linebuf1[col_count];
            linebuf2_data <= linebuf2[col_count];
        end
    end

    // Memory writes
    always @(posedge clk) begin
        if (pixel_valid)
            linebuf1[col_count] <= pixel_in;

        if (delayed_valid)
            linebuf2[delayed_col] <= linebuf1_data;
    end

    // Input pipeline and position tracking
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            row_count <= 0;
            col_count <= 0;

            delayed_valid <= 0;
            delayed_row <= 0;
            delayed_col <= 0;
            delayed_pixel <= 0;
        end
        else begin
            delayed_valid <= pixel_valid;

            if (pixel_valid) begin
                delayed_row <= row_count;
                delayed_col <= col_count;
                delayed_pixel <= pixel_in;

                if (col_count == IMG_WIDTH-1) begin
                    col_count <= 0;
                    row_count <= row_count + 1;
                end
                else begin
                    col_count <= col_count + 1;
                end
            end
        end
    end

    // Generate the 3x3 sliding window
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            window_valid <= 0;

            top_left <= 0; top_mid <= 0;
            mid_left <= 0; mid_mid <= 0;
            bot_left <= 0; bot_mid <= 0;

            p00 <= 0; p01 <= 0; p02 <= 0;
            p10 <= 0; p11 <= 0; p12 <= 0;
            p20 <= 0; p21 <= 0; p22 <= 0;
        end
        else begin
            window_valid <= 0;

            if (delayed_valid) begin

                if (delayed_row >= 2 && delayed_col >= 2) begin
                    p00 <= top_left;
                    p01 <= top_mid;
                    p02 <= linebuf2_data;

                    p10 <= mid_left;
                    p11 <= mid_mid;
                    p12 <= linebuf1_data;

                    p20 <= bot_left;
                    p21 <= bot_mid;
                    p22 <= delayed_pixel;

                    window_valid <= 1;
                end

                top_left <= top_mid;
                top_mid <= linebuf2_data;

                mid_left <= mid_mid;
                mid_mid <= linebuf1_data;

                bot_left <= bot_mid;
                bot_mid <= delayed_pixel;
            end
        end
    end

endmodule
