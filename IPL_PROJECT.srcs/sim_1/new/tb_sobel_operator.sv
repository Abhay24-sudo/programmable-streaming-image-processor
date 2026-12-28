`timescale 1ns / 1ps

module tb_sobel_operator;

    reg [7:0] p00, p01, p02;
    reg [7:0] p10, p11, p12;
    reg [7:0] p20, p21, p22;

    wire [7:0] edge_pixel;

    sobel_operator uut (
        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),
        .edge_pixel(edge_pixel)
    );

    initial begin

        // Test 1: Uniform black image
        {p00,p01,p02,p10,p11,p12,p20,p21,p22} = 72'd0;
        #10;
        $display("Black: %d", edge_pixel);

        // Test 2: Uniform white image
        {p00,p01,p02,p10,p11,p12,p20,p21,p22} = {9{8'd255}};
        #10;
        $display("White: %d", edge_pixel);

        // Test 3: Vertical edge
        p00=0; p01=0; p02=255;
        p10=0; p11=0; p12=255;
        p20=0; p21=0; p22=255;
        #10;
        $display("Vertical edge: %d", edge_pixel);

        // Test 4: Horizontal edge
        p00=0; p01=0; p02=0;
        p10=0; p11=0; p12=0;
        p20=255; p21=255; p22=255;
        #10;
        $display("Horizontal edge: %d", edge_pixel);

        // Test 5: Uniform grey
        {p00,p01,p02,p10,p11,p12,p20,p21,p22} = {9{8'd128}};
        #10;
        $display("Uniform grey: %d", edge_pixel);

        $finish;
    end

endmodule

