
`timescale 1ns / 1ps

module tb_sobel_stream;

    reg clk = 0;
    reg rst = 1;
    reg pixel_valid = 0;
    reg [7:0] pixel_in;

    wire edge_valid;
    wire [7:0] edge_pixel;

    integer i;

    reg [7:0] image [0:24];

    // Instantiate complete Sobel pipeline
    sobel_stream #(
        .IMG_WIDTH(5)
    ) uut (
        .clk(clk),
        .rst(rst),
        .pixel_valid(pixel_valid),
        .pixel_in(pixel_in),
        .edge_valid(edge_valid),
        .edge_pixel(edge_pixel)
    );

    always #5 clk = ~clk;

    initial begin

        // 5x5 test image
        for (i = 0; i < 25; i = i + 1)
            image[i] = i + 1;

        // Reset
        repeat(2) @(negedge clk);
        rst = 0;

        $display("Starting Sobel streaming test...");
        $display("--------------------------------");

        // Send pixels
        for (i = 0; i < 25; i = i + 1) begin

            @(negedge clk);
            pixel_in = image[i];
            pixel_valid = 1;

            @(posedge clk);
            #1;

            if (edge_valid)
                $display("Edge pixel: %0d", edge_pixel);

        end

        @(negedge clk);
        pixel_valid = 0;

        repeat(2) @(posedge clk);

        $display("--------------------------------");
        $display("Sobel streaming test completed!");

        $finish;
    end

endmodule

