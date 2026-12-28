IMAGE PROCESSING - SYSTEMVERILOG VERIFICATION ENVIRONMENT
=========================================================

This folder adds a class-based verification environment around the existing
image_processing_top RTL. It replays the same 640x480 RGB image memory used
by the original full-image testbench.

FILES
-----
img_if.sv                    Interface between TB components and DUT
transaction.sv               Transaction data object
generator.sv                 Reads the existing image array and creates RGB transactions
driver.sv                    Drives transactions into the DUT
monitor.sv                   Observes valid input/output activity
scoreboard.sv                Checks output pixel counts for each mode
coverage.sv                  Functional covergroup and cross coverage
environment.sv               Instantiates and connects all verification components
tb_image_processing_env.sv   Top-level testbench

IMPORTANT
---------
1. Keep your existing RTL files unchanged.
2. Copy these files into your Vivado project as simulation sources.
3. Add them in the compile order shown at the top of tb_image_processing_env.sv.
4. Copy your existing pixel_rgb_640x480.mem into the Vivado simulation run
   directory (the directory from which XSim executes), or change the
   $readmemh path to the correct path on your machine.
5. The testbench expects exactly 640*480 = 307200 RGB words in that file.
6. Filter modes are tested after a reset between runs because the line-buffer
   row/column state must restart at the first pixel.
7. Expected valid output counts:
      BYPASS      307200
      GRAYSCALE   307200
      GAUSSIAN    304964
      SHARPEN     304964
      LAPLACIAN   304964
      SOBEL       304964

SCOPE / LIMITATIONS
-------------------
- This environment replays the existing image; it does not randomize RGB values.
- The scoreboard currently checks valid output counts, not pixel-by-pixel
  equality against golden output files.
- Your existing full-image testbench and Python reference comparison remain
  the pixel-accuracy verification.
- Functional coverage samples mode and filter selection. Since filter_mode is
  irrelevant in BYPASS and GRAYSCALE, the cross can show combinations that
  are not meaningful; interpret filter coverage primarily when mode=FILTER.
- No claim of physical FPGA-board testing is made.
