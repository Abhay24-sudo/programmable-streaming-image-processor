`timescale 1ns / 1ps

module tb_grayscale_stream;

    logic clk;
    logic rst;
    logic valid_in;

    logic [7:0] R, G, B;

    wire [7:0] Gray;
    wire valid_out;

    // Instantiate DUT
    grayscale_stream uut (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),
        .R(R),
        .G(G),
        .B(B),
        .Gray(Gray),
        .valid_out(valid_out)
    );

    // Generate 10ns clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Apply pixel and verify output
    task automatic send_pixel(
        input [7:0] red,
        input [7:0] green,
        input [7:0] blue,
        input [7:0] expected
    );
    begin
        @(negedge clk);

        valid_in = 1;
        R = red;
        G = green;
        B = blue;

        @(posedge clk);
        #1;

        if (valid_out && Gray === expected)
            $display("PASS: RGB=%d,%d,%d Gray=%d",
                     R, G, B, Gray);
        else
            $display("FAIL: RGB=%d,%d,%d Gray=%d Expected=%d",
                     R, G, B, Gray, expected);
    end
    endtask

    initial begin

        rst = 1;
        valid_in = 0;
        R = 0;
        G = 0;
        B = 0;

        // Reset
        repeat(2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        $display("Starting streaming grayscale test");

        send_pixel(255,255,255,255);
        send_pixel(0,0,0,0);
        send_pixel(255,0,0,76);
        send_pixel(0,255,0,149);
        send_pixel(0,0,255,28);

        // Test invalid input
        @(negedge clk);
        valid_in = 0;

        @(posedge clk);
        #1;

        if (valid_out == 0)
            $display("PASS: Invalid input correctly propagated");
        else
            $display("FAIL: valid_out should be 0");

        $display("Streaming test completed");

        $finish;

    end

endmodule

