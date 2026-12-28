`timescale 1ns / 1ps

module tb_programmable;

    reg clk = 0;
    reg rst = 1;
    reg valid_in = 0;

    reg [1:0] mode;
    reg [7:0] R, G, B;
    reg [7:0] sobel_threshold;

    wire [23:0] pixel_out;
    wire valid_out;

    reg [7:0] image [0:24];

    integer i;
    integer edge_count;
    integer errors;

    image_processing_top #(
        .IMG_WIDTH(5)
    ) uut (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),
        .mode(mode),
        .sobel_threshold(sobel_threshold),
        .R(R),
        .G(G),
        .B(B),
        .pixel_out(pixel_out),
        .valid_out(valid_out)
    );

    always #5 clk = ~clk;

    task reset_dut;
        begin
            rst = 1;
            valid_in = 0;
            repeat(2) @(negedge clk);
            rst = 0;
        end
    endtask

    // Test Sobel using a selected threshold
    task run_sobel_test;
        input [7:0] test_threshold;
        input [23:0] expected_output;

        begin
            sobel_threshold = test_threshold;
            edge_count = 0;
            errors = 0;

            reset_dut();

            for (i = 0; i < 25; i = i + 1) begin
                @(negedge clk);

                R = image[i];
                G = image[i];
                B = image[i];

                valid_in = 1;

                @(posedge clk);
                #1;

                if (valid_out) begin
                    edge_count = edge_count + 1;

                    if (pixel_out !== expected_output) begin
                        errors = errors + 1;
                        $display("FAIL: Threshold=%0d Pixel=%0d Output=%h",
                                 test_threshold, edge_count, pixel_out);
                    end
                end
            end

            @(negedge clk);
            valid_in = 0;

            repeat(3) begin
                @(posedge clk);
                #1;

                if (valid_out) begin
                    edge_count = edge_count + 1;

                    if (pixel_out !== expected_output) begin
                        errors = errors + 1;
                        $display("FAIL: Threshold=%0d Pixel=%0d Output=%h",
                                 test_threshold, edge_count, pixel_out);
                    end
                end
            end

            if (edge_count == 9 && errors == 0)
                $display("SOBEL THRESHOLD %0d: PASS", test_threshold);
            else
                $display("SOBEL THRESHOLD %0d: FAIL (Outputs=%0d Errors=%0d)",
                         test_threshold, edge_count, errors);
        end
    endtask

    initial begin

        R = 0;
        G = 0;
        B = 0;
        mode = 0;
        sobel_threshold = 30;

        for (i = 0; i < 25; i = i + 1)
            image[i] = i + 1;

        // BYPASS TEST
        $display("Starting BYPASS test...");

        mode = 2'b00;
        reset_dut();

        @(negedge clk);
        R = 8'hFF;
        G = 8'h80;
        B = 8'h40;
        valid_in = 1;

        @(posedge clk);
        #1;

        if (valid_out && pixel_out == 24'hFF8040)
            $display("BYPASS: PASS");
        else
            $display("BYPASS: FAIL, Output=%h", pixel_out);

        @(negedge clk);
        valid_in = 0;
        repeat(4) @(negedge clk);

        // GRAYSCALE TEST
        $display("Starting GRAYSCALE test...");

        mode = 2'b01;
        reset_dut();

        @(negedge clk);
        R = 8'hFF;
        G = 8'h00;
        B = 8'h00;
        valid_in = 1;

        @(posedge clk);
        #1;

        if (valid_out && pixel_out == 24'h4C4C4C)
            $display("GRAYSCALE: PASS");
        else
            $display("GRAYSCALE: FAIL, Output=%h", pixel_out);

        @(negedge clk);
        valid_in = 0;
        repeat(4) @(negedge clk);

        // SOBEL TESTS
        $display("Starting programmable SOBEL tests...");

        mode = 2'b10;

        run_sobel_test(8'd30, 24'hFFFFFF);
        run_sobel_test(8'd49, 24'h000000);

        $display("--------------------------------");
        $display("Programmable accelerator test completed!");
        $display("--------------------------------");

        $finish;

    end

endmodule
