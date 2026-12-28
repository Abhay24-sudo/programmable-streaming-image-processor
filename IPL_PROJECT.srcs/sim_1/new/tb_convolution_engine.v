
`timescale 1ns / 1ps

module tb_convolution_engine;

    reg [7:0] p00, p01, p02;
    reg [7:0] p10, p11, p12;
    reg [7:0] p20, p21, p22;
    reg [1:0] filter_mode;

    wire [7:0] pixel_out;

    convolution_engine uut (
        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),
        .filter_mode(filter_mode),
        .pixel_out(pixel_out)
    );

    initial begin

        // Non-uniform 3x3 pixel window
        p00=1; p01=2; p02=3;
        p10=4; p11=5; p12=6;
        p20=7; p21=8; p22=9;

        // Gaussian Blur
        filter_mode = 2'b00;
        #10;
        if (pixel_out == 5)
            $display("GAUSSIAN: PASS");
        else
            $display("GAUSSIAN: FAIL - %d", pixel_out);

        // Sharpen
        filter_mode = 2'b01;
        #10;
        if (pixel_out == 5)
            $display("SHARPEN: PASS");
        else
            $display("SHARPEN: FAIL - %d", pixel_out);

        // Laplacian
        filter_mode = 2'b10;
        #10;
        if (pixel_out == 0)
            $display("LAPLACIAN: PASS");
        else
            $display("LAPLACIAN: FAIL - %d", pixel_out);

        // Sobel
        filter_mode = 2'b11;
        #10;
        if (pixel_out == 32)
            $display("SOBEL: PASS");
        else
            $display("SOBEL: FAIL - %d", pixel_out);

        $display("--------------------------------");
        $display("NON-UNIFORM FILTER TEST COMPLETED");
        $display("--------------------------------");

        $finish;
    end

endmodule
