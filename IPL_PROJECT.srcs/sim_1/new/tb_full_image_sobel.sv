
`timescale 1ns / 1ps

module tb_full_image_sobel;

    reg clk = 0;
    reg rst = 1;
    reg valid_in = 0;

    reg [1:0] mode = 2'b10;

    reg [7:0] R, G, B;

    wire [23:0] pixel_out;
    wire valid_out;

    reg [23:0] pixel_mem [0:16383];

    integer i;
    integer outfile;
    integer output_count = 0;

    image_processing_top #(
        .IMG_WIDTH(128)
    ) uut (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),
        .mode(mode),
        .R(R),
        .G(G),
        .B(B),
        .pixel_out(pixel_out),
        .valid_out(valid_out)
    );

    always #5 clk = ~clk;

    initial begin

        $readmemh(
            "C:/Users/kiran/OneDrive/Desktop/IMAGE_PROC_PROJECT/Python/pixel_rgb.mem",
            pixel_mem
        );

        outfile = $fopen(
            "C:/Users/kiran/OneDrive/Desktop/IMAGE_PROC_PROJECT/Output/sobel_output.mem",
            "w"
        );

        if (outfile == 0) begin
            $display("ERROR: Could not create output file");
            $finish;
        end

        repeat (3) @(negedge clk);
        rst = 0;

        $display("Starting full-image Sobel processing...");

        for (i = 0; i < 16384; i = i + 1) begin

            @(negedge clk);

            R = pixel_mem[i][23:16];
            G = pixel_mem[i][15:8];
            B = pixel_mem[i][7:0];

            valid_in = 1;

            @(posedge clk);
            #1;

            if (valid_out) begin
                $fdisplay(outfile, "%06X", pixel_out);
                output_count = output_count + 1;
            end

        end

        @(negedge clk);
        valid_in = 0;

        // Drain the processing pipeline
        repeat (5) begin
            @(posedge clk);
            #1;

            if (valid_out) begin
                $fdisplay(outfile, "%06X", pixel_out);
                output_count = output_count + 1;
            end
        end

        $fclose(outfile);

        $display("--------------------------------");
        $display("Input pixels: %0d", i);
        $display("Sobel output pixels: %0d", output_count);

        if (output_count == 15876)
            $display("FULL IMAGE SOBEL TEST: PASS");
        else
            $display("FULL IMAGE SOBEL TEST: FAIL");

        $display("--------------------------------");

        $finish;

    end

endmodule
