
`timescale 1ns / 1ps

module tb_image_processing_top;

    parameter IMG_WIDTH = 640;
    parameter IMG_HEIGHT = 480;
    parameter TOTAL_PIXELS = IMG_WIDTH * IMG_HEIGHT;

    parameter FILTER_PIXELS = (IMG_WIDTH - 2) * (IMG_HEIGHT - 2);

    reg clk;
    reg rst;
    reg valid_in;

    reg [1:0] mode;
    reg [1:0] filter_mode;
    reg [7:0] sobel_threshold;

    reg [7:0] R, G, B;

    wire [23:0] pixel_out;
    wire valid_out;

    reg [23:0] image_mem [0:TOTAL_PIXELS-1];

    integer output_count;
    integer file_handle;
    integer i;
    integer errors;

    image_processing_top #(
        .IMG_WIDTH(IMG_WIDTH)
    ) DUT (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),

        .mode(mode),
        .filter_mode(filter_mode),
        .sobel_threshold(sobel_threshold),

        .R(R),
        .G(G),
        .B(B),

        .pixel_out(pixel_out),
        .valid_out(valid_out)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Capture valid output pixels
    always @(posedge clk) begin
        if (valid_out) begin
            output_count = output_count + 1;

            if (file_handle != 0)
                $fwrite(file_handle, "%06h\n", pixel_out);
        end
    end

    // Process and capture one complete image
    task run_image;

        input [1:0] operating_mode;
        input [1:0] selected_filter;
        input [7:0] threshold_value;
        input [8*40-1:0] output_filename;
        input integer expected_pixels;

        begin

            $display("--------------------------------");
            $display("Starting mode: %0d Filter: %0d",
                     operating_mode, selected_filter);

            file_handle = $fopen(output_filename, "w");

            if (file_handle == 0) begin
                $display("ERROR: Could not open output file!");
                $finish;
            end

            output_count = 0;

            mode = operating_mode;
            filter_mode = selected_filter;
            sobel_threshold = threshold_value;

            rst = 1;
            valid_in = 0;

            repeat (3) @(negedge clk);

            rst = 0;

            // Send all 307200 RGB pixels
            for (i = 0; i < TOTAL_PIXELS; i = i + 1) begin

                @(negedge clk);

                valid_in = 1;

                R = image_mem[i][23:16];
                G = image_mem[i][15:8];
                B = image_mem[i][7:0];

            end

            @(negedge clk);
            valid_in = 0;

            // Allow the pipeline to finish
            repeat (30) @(negedge clk);

            $fclose(file_handle);
            file_handle = 0;

            $display("Expected pixels: %0d", expected_pixels);
            $display("Captured pixels: %0d", output_count);

            if (output_count == expected_pixels)
                $display("RESULT: PASS");
            else begin
                $display("RESULT: FAIL");
                errors = errors + 1;
            end

        end

    endtask

    // Main test sequence
    initial begin

        rst = 1;
        valid_in = 0;

        mode = 0;
        filter_mode = 0;
        sobel_threshold = 40;

        R = 0;
        G = 0;
        B = 0;

        output_count = 0;
        file_handle = 0;
        errors = 0;

        // Load original 640x480 RGB image
        $display("Loading input image...");

        $readmemh(
            "C:/Users/kiran/OneDrive/Desktop/IMAGE_PROC_PROJECT/Python/pixel_rgb_640x480.mem",
            image_mem
        );

        repeat (5) @(negedge clk);

        $display("Input image loaded.");
        $display("Image dimensions: %0d x %0d", IMG_WIDTH, IMG_HEIGHT);
        $display("Total input pixels: %0d", TOTAL_PIXELS);

        // BYPASS
        run_image(
            2'b00, 2'b00, 8'd40,
            "bypass_output.mem", TOTAL_PIXELS
        );

        // GRAYSCALE
        run_image(
            2'b01, 2'b00, 8'd40,
            "grayscale_output.mem", TOTAL_PIXELS
        );

        // GAUSSIAN
        run_image(
            2'b10, 2'b00, 8'd40,
            "gaussian_output.mem", FILTER_PIXELS
        );

        // SHARPEN
        run_image(
            2'b10, 2'b01, 8'd40,
            "sharpen_output.mem", FILTER_PIXELS
        );

        // LAPLACIAN
        run_image(
            2'b10, 2'b10, 8'd40,
            "laplacian_output.mem", FILTER_PIXELS
        );

        // SOBEL
        run_image(
            2'b10, 2'b11, 8'd160,
            "sobel_output.mem", FILTER_PIXELS
        );

        $display("--------------------------------");
        $display("FULL IMAGE TEST COMPLETED");
        $display("Failed tests: %0d", errors);
        $display("--------------------------------");

        $finish;

    end

endmodule
