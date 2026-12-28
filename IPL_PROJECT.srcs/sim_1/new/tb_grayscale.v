`timescale 1ns / 1ps
module tb_grayscale;

    reg [7:0] R, G, B;
    wire [7:0] Gray;

    // Instantiate the grayscale module
    grayscale uut (
        .R(R),
        .G(G),
        .B(B),
        .Gray(Gray)
    );

    initial begin

        $display("R   G   B   | Gray");
        $display("-------------------");

        // Test 1: White
        R = 255; G = 255; B = 255;
        #10;
        $display("%d  %d  %d  | %d", R, G, B, Gray);

        // Test 2: Black
        R = 0; G = 0; B = 0;
        #10;
        $display("%d  %d  %d  | %d", R, G, B, Gray);

        // Test 3: Red
        R = 255; G = 0; B = 0;
        #10;
        $display("%d  %d  %d  | %d", R, G, B, Gray);

        // Test 4: Green
        R = 0; G = 255; B = 0;
        #10;
        $display("%d  %d  %d  | %d", R, G, B, Gray);

        // Test 5: Blue
        R = 0; G = 0; B = 255;
        #10;
        $display("%d  %d  %d  | %d", R, G, B, Gray);

        $finish;

    end

endmodule

