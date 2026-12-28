`timescale 1ns/1ps

// Compile order in Vivado:
// img_if.sv, transaction.sv, generator.sv, driver.sv, monitor.sv,
// scoreboard.sv, coverage.sv, environment.sv, then this file.

module tb_image_processing_env;
    localparam IMG_WIDTH = 640;
    localparam IMG_HEIGHT = 480;
    localparam TOTAL_PIXELS = IMG_WIDTH * IMG_HEIGHT;
    localparam FILTER_PIXELS = (IMG_WIDTH-2) * (IMG_HEIGHT-2);

    logic clk = 0;
    logic [23:0] image_mem [0:TOTAL_PIXELS-1];

    always #5 clk = ~clk;

    img_if intf(clk);

    image_processing_top #(.IMG_WIDTH(IMG_WIDTH)) DUT (
        .clk(clk),
        .rst(intf.rst),
        .valid_in(intf.valid_in),
        .mode(intf.mode),
        .filter_mode(intf.filter_mode),
        .sobel_threshold(intf.sobel_threshold),
        .R(intf.R), .G(intf.G), .B(intf.B),
        .pixel_out(intf.pixel_out),
        .valid_out(intf.valid_out)
    );

    img_environment env;

    initial begin
        env = new(intf);
        $display("Loading existing 640x480 RGB image memory...");
        $readmemh("pixel_rgb_640x480.mem", image_mem);

        env.start();
        env.reset();

        $display("TEST 1: BYPASS");
        env.run_image(image_mem, 2'b00, 2'b00, 8'd160, TOTAL_PIXELS);

        $display("TEST 2: GRAYSCALE");
        env.reset();
        env.run_image(image_mem, 2'b01, 2'b00, 8'd160, TOTAL_PIXELS);

        $display("TEST 3: GAUSSIAN");
        env.reset();
        env.run_image(image_mem, 2'b10, 2'b00, 8'd160, FILTER_PIXELS);

        $display("TEST 4: SHARPEN");
        env.reset();
        env.run_image(image_mem, 2'b10, 2'b01, 8'd160, FILTER_PIXELS);

        $display("TEST 5: LAPLACIAN");
        env.reset();
        env.run_image(image_mem, 2'b10, 2'b10, 8'd160, FILTER_PIXELS);

        $display("TEST 6: SOBEL");
        env.reset();
        env.run_image(image_mem, 2'b10, 2'b11, 8'd160, FILTER_PIXELS);

        env.report();
        $finish;
    end
endmodule
