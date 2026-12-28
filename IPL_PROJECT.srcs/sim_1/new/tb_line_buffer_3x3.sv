
`timescale 1ns / 1ps

module tb_line_buffer_3x3;

    reg clk = 0;
    reg rst = 1;
    reg pixel_valid = 0;
    reg [7:0] pixel_in;

    wire window_valid;

    wire [7:0] p00, p01, p02;
    wire [7:0] p10, p11, p12;
    wire [7:0] p20, p21, p22;

    reg [7:0] image [0:24];

    integer i;
    integer window_count = 0;

    // Instantiate line buffer
    line_buffer_3x3 #(
        .IMG_WIDTH(5)
    ) uut (
        .clk(clk),
        .rst(rst),
        .pixel_valid(pixel_valid),
        .pixel_in(pixel_in),
        .window_valid(window_valid),

        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Task to check output windows
    task check_window;
        begin
            if (window_valid) begin

                window_count = window_count + 1;

                $display(
                    "Window: %0d %0d %0d | %0d %0d %0d | %0d %0d %0d",
                    p00, p01, p02,
                    p10, p11, p12,
                    p20, p21, p22
                );

            end
        end
    endtask

    initial begin

        $display("--------------------------------");
        $display("Starting 3x3 Line Buffer Test");
        $display("--------------------------------");

        // Initialize image with values 1 to 25
        for (i = 0; i < 25; i = i + 1)
            image[i] = i + 1;

        // Reset
        repeat(2) @(negedge clk);
        rst = 0;

        // Feed 5x5 image
        for (i = 0; i < 25; i = i + 1) begin

            @(negedge clk);
            pixel_in = image[i];
            pixel_valid = 1;

            @(posedge clk);
            #1;
            check_window();

        end

        // Stop input
        @(negedge clk);
        pixel_valid = 0;

        // Drain pipeline
        repeat(3) begin
            @(posedge clk);
            #1;
            check_window();
        end

        // Final result
        $display("--------------------------------");
        $display("Total windows generated: %0d", window_count);

        if (window_count == 9)
            $display("LINE BUFFER TEST: PASS");
        else
            $display("LINE BUFFER TEST: FAIL");

        $display("--------------------------------");

        $finish;

    end

endmodule
