`timescale 1ns / 1ps

module grayscale_stream (

    input wire clk,
    input wire rst,

    input wire valid_in,

    input wire [7:0] R,
    input wire [7:0] G,
    input wire [7:0] B,

    output reg [7:0] Gray,
    output reg valid_out

);

    wire [15:0] red_term;
    wire [15:0] green_term;
    wire [15:0] blue_term;

    wire [15:0] sum;

    assign red_term   = R * 16'd77;
    assign green_term = G * 16'd150;
    assign blue_term  = B * 16'd29;

    assign sum = red_term + green_term + blue_term;

    always @(posedge clk or posedge rst)
    begin

        if (rst)
        begin
            Gray <= 8'd0;
            valid_out <= 1'b0;
        end

        else
        begin

            valid_out <= valid_in;

            if (valid_in)
                Gray <= sum[15:8];

        end

    end

endmodule

