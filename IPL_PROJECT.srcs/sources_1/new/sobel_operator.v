`timescale 1ns / 1ps

module sobel_operator (
    input wire [7:0] p00, p01, p02,
    input wire [7:0] p10, p11, p12,
    input wire [7:0] p20, p21, p22,

    input wire [7:0] threshold,

    output reg [7:0] edge_pixel
);

    reg signed [11:0] gx, gy;
    reg [11:0] abs_gx, abs_gy;
    reg [11:0] magnitude;

    always @(*) begin

        // Horizontal gradient
        gx = -$signed({4'b0, p00})
             + $signed({4'b0, p02})
             - ($signed({4'b0, p10}) <<< 1)
             + ($signed({4'b0, p12}) <<< 1)
             - $signed({4'b0, p20})
             + $signed({4'b0, p22});

        // Vertical gradient
        gy = -$signed({4'b0, p00})
             - ($signed({4'b0, p01}) <<< 1)
             - $signed({4'b0, p02})
             + $signed({4'b0, p20})
             + ($signed({4'b0, p21}) <<< 1)
             + $signed({4'b0, p22});

        // Absolute values
        abs_gx = gx[11] ? -gx : gx;
        abs_gy = gy[11] ? -gy : gy;

        // Approximate gradient magnitude
        magnitude = abs_gx + abs_gy;

        // Programmable threshold
        if (magnitude >= threshold)
            edge_pixel = 8'd255;
        else
            edge_pixel = 8'd0;

    end

endmodule
