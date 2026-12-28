`timescale 1ns / 1ps

module grayscale (
    input  wire [7:0] R,
    input  wire [7:0] G,
    input  wire [7:0] B,
    output wire [7:0] Gray
);

    wire [15:0] red_term;
    wire [15:0] green_term;
    wire [15:0] blue_term;
    wire [15:0] sum;

    assign red_term   = R * 16'd77;
    assign green_term = G * 16'd150;
    assign blue_term  = B * 16'd29;

    assign sum = red_term + green_term + blue_term;

    assign Gray = sum[15:8];

endmodule

