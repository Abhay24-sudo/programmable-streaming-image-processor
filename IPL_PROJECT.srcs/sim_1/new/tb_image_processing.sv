
`timescale 1ns / 1ps

module tb_image_processing;

    reg clk = 0;
    reg rst = 1;
    reg valid_in = 0;

    reg [7:0] R, G, B;

    wire edge_valid;
    wire [7:0] edge_pixel;

    reg [23:0] pixel_mem [0:16383];

    integer i;
    integer outfile;
    integer pixel_count = 0;

    // Complete image processing accelerator
    image_processing_top #(
        .IMG_WIDTH(128)
    ) uut (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),
        .R(R),
        .G(G),
        .B(B),
        .edge_valid(edge_valid),
        .edge_pixel(edge_pixel)
    );

    always #5 clk = ~clk;

    initial begin

        // Load RGB image pixels
        $readmemh(
            "C:/Users/kiran/OneDrive/Desktop/IMAGE_PROC_PROJECT/Python/pixel_rgb.mem",
            pixel_mem
        );

        // Create output file
        outfile = $fopen(
            "C:/Users/kiran/OneDrive/Desktop/IMAGE_PROC_PROJECT/Output/sobel_output.mem",
            "w"
        );

        if (outfile == 0) begin
            $display("ERROR: Cannot create output file!");
            $finish;
        end

        // Reset
        repeat(2) @(negedge clk);
        rst = 0;

        $display("Starting complete image processing...");
        
        // Stream RGB pixels
        for (i = 0; i < 16384; i = i + 1) begin

            @(negedge clk);

            R = pixel_mem[i][23:16];
            G = pixel_mem[i][15:8];
            B = pixel_mem[i][7:0];

            valid_in = 1;

            @(posedge clk);
            #1;

            if (edge_valid) begin
                $fdisplay(outfile, "%02X", edge_pixel);
                pixel_count = pixel_count + 1;
            end

        end

        // Stop input and drain pipeline
        @(negedge clk);
        valid_in = 0;

        repeat(3) begin
            @(posedge clk);
            #1;

            if (edge_valid) begin
                $fdisplay(outfile, "%02X", edge_pixel);
                pixel_count = pixel_count + 1;
            end
        end

        $fclose(outfile);

        $display("--------------------------------");
        $display("Image processing completed!");
        $display("Input pixels: 16384");
        $display("Output edge pixels: %0d", pixel_count);
        $display("Expected edge pixels: 15876");
        $display("--------------------------------");

        $finish;

    end

endmodule
