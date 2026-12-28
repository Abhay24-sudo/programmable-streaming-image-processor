`timescale 1ns / 1ps

module convolution_engine (
    input wire clk,
    input wire rst,

    input wire [7:0] p00, p01, p02,
    input wire [7:0] p10, p11, p12,
    input wire [7:0] p20, p21, p22,

    input wire [1:0] filter_mode,
    input wire [7:0] threshold,
    input wire valid_in,

    output reg [7:0] pixel_out,
    output reg valid_out
);

    // Stage 1: Partial convolution calculations
    function signed [19:0] calc_row;
        input [7:0] a, b, c;
        input [1:0] mode;
        input [1:0] row_idx;

        reg signed [19:0] aa, bb, cc;

        begin
            aa = $signed({12'b0, a});
            bb = $signed({12'b0, b});
            cc = $signed({12'b0, c});

            case (mode)

                // Gaussian
                2'b00: begin
                    calc_row = aa + (bb <<< 1) + cc;

                    if (row_idx == 1)
                        calc_row = calc_row <<< 1;
                end

                // Sharpen
                2'b01: begin
                    if (row_idx == 1)
                        calc_row = -aa + (bb <<< 2) + bb - cc;
                    else
                        calc_row = -bb;
                end

                // Laplacian
                2'b10: begin
                    if (row_idx == 1)
                        calc_row = (bb <<< 2) - aa - cc;
                    else
                        calc_row = -bb;
                end

                // Sobel Gx
                2'b11: begin
                    if (row_idx == 1)
                        calc_row = (cc - aa) <<< 1;
                    else
                        calc_row = cc - aa;
                end

            endcase
        end
    endfunction

    // Sobel Gy row calculations
    function signed [19:0] calc_gy;
        input [7:0] a, b, c;
        input [1:0] row_idx;

        reg signed [19:0] aa, bb, cc;

        begin
            aa = $signed({12'b0, a});
            bb = $signed({12'b0, b});
            cc = $signed({12'b0, c});

            if (row_idx == 0)
                calc_gy = -aa - (bb <<< 1) - cc;
            else if (row_idx == 2)
                calc_gy = aa + (bb <<< 1) + cc;
            else
                calc_gy = 0;
        end
    endfunction

    // Pipeline registers
    reg signed [19:0] row0_reg;
    reg signed [19:0] row1_reg;
    reg signed [19:0] row2_reg;

    reg signed [19:0] gy_top_reg;
    reg signed [19:0] gy_bottom_reg;

    reg [1:0] mode_reg;
    reg [7:0] threshold_reg;

    reg valid_stage1;

    reg signed [19:0] total;
    reg signed [19:0] gx;
    reg signed [19:0] gy;
    reg signed [19:0] magnitude;

    // Two-stage pipeline
    always @(posedge clk or posedge rst) begin

        if (rst) begin

            row0_reg <= 0;
            row1_reg <= 0;
            row2_reg <= 0;

            gy_top_reg <= 0;
            gy_bottom_reg <= 0;

            mode_reg <= 0;
            threshold_reg <= 0;

            valid_stage1 <= 0;
            valid_out <= 0;
            pixel_out <= 0;

        end

        else begin

            // Stage 1: Calculate partial sums
            row0_reg <= calc_row(p00, p01, p02, filter_mode, 0);
            row1_reg <= calc_row(p10, p11, p12, filter_mode, 1);
            row2_reg <= calc_row(p20, p21, p22, filter_mode, 2);

            gy_top_reg <= calc_gy(p00, p01, p02, 0);
            gy_bottom_reg <= calc_gy(p20, p21, p22, 2);

            mode_reg <= filter_mode;
            threshold_reg <= threshold;

            valid_stage1 <= valid_in;

            // Stage 2: Accumulation and output processing
            total = row0_reg + row1_reg + row2_reg;

            gx = total;
            gy = gy_top_reg + gy_bottom_reg;

            magnitude = 0;
            pixel_out <= 0;

            case (mode_reg)

                // Gaussian
                2'b00: begin
                    if ((total >>> 4) > 255)
                        pixel_out <= 255;
                    else if (total < 0)
                        pixel_out <= 0;
                    else
                        pixel_out <= total >>> 4;
                end

                // Sharpen
                2'b01: begin
                    if (total < 0)
                        pixel_out <= 0;
                    else if (total > 255)
                        pixel_out <= 255;
                    else
                        pixel_out <= total[7:0];
                end

                // Laplacian
                2'b10: begin
                    magnitude = total[19] ? -total : total;

                    if (magnitude > 255)
                        pixel_out <= 255;
                    else
                        pixel_out <= magnitude[7:0];
                end

                // Sobel
                2'b11: begin
                    gx = total;
                    magnitude =
                        (gx[19] ? -gx : gx) +
                        (gy[19] ? -gy : gy);

                    if (magnitude >= threshold_reg)
                        pixel_out <= 255;
                    else
                        pixel_out <= 0;
                end

            endcase

            valid_out <= valid_stage1;

        end
    end

endmodule
