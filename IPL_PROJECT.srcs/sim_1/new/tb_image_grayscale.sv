
`timescale 1ns / 1ps

module tb_image_grayscale;

    reg clk = 0;
    reg rst = 1;
    reg valid_in = 0;
    reg [7:0] R, G, B;

    wire [7:0] Gray;
    wire valid_out;

    reg [23:0] pixel_mem [0:16383];
    integer i;
    integer outfile;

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

    always #5 clk = ~clk;

    initial begin
        $readmemh("C:/Users/kiran/OneDrive/Desktop/IMAGE_PROC_PROJECT/Python/pixel_rgb.mem", pixel_mem);

        outfile = $fopen("C:/Users/kiran/OneDrive/Desktop/IMAGE_PROC_PROJECT/Output/grayscale_output.mem", "w");

        if (outfile == 0) begin
            $display("ERROR: Could not create output file");
            $finish;
        end

        repeat (2) @(posedge clk);
        rst = 0;

        for (i = 0; i < 16384; i = i + 1) begin
            @(negedge clk);
            R = pixel_mem[i][23:16];
            G = pixel_mem[i][15:8];
            B = pixel_mem[i][7:0];
            valid_in = 1;

            @(posedge clk);
            #1;
            if (valid_out)
                $fdisplay(outfile, "%02X", Gray);
        end

        @(negedge clk);
        valid_in = 0;

        @(posedge clk);
        #1;
        $fclose(outfile);

        $display("Image grayscale processing completed!");
        $display("Pixels processed: %0d", i);
        $finish;
    end

endmodule
