# Programmable Streaming Hardware Accelerator for Image Processing

A pixel-streaming image-processing pipeline in Verilog/SystemVerilog for a 640×480 RGB frame, built and verified in Xilinx Vivado.
Developed for Internship II (24ECE158) at Cranes Varsity, BNM Institute of Technology, Bengaluru.

## Modes

| `mode` | Output |
|---|---|
| `00` | Bypass (RGB passthrough) |
| `01` | Grayscale, `Y = (77R + 150G + 29B) >> 8` |
| `10` | Filter selected by `filter_mode` |
| `11` | Reserved (output 0, `valid_out` = 0) |

| `filter_mode` | Filter |
|---|---|
| `00` | Gaussian blur, kernel `[1 2 1; 2 4 2; 1 2 1] / 16` |
| `01` | Sharpen, kernel `[0 -1 0; -1 5 -1; 0 -1 0]`, clamped to 0–255 |
| `10` | Laplacian, kernel `[0 -1 0; -1 4 -1; 0 -1 0]`, absolute value, saturated at 255 |
| `11` | Sobel, `|Gx| + |Gy| >= sobel_threshold` gives 255, else 0 |

## Architecture

Grayscale stage → two 640×8-bit line buffers → 3×3 sliding window → single configurable two-stage convolution engine → output mux.

- Pixels stream in once; only two image lines are stored (about 1.3 KB instead of a 307 KB frame buffer).
- Filtered outputs cover the valid 638×478 window region.
- The design needs a reset between frames.

Top-level ports: `clk`, `rst` (async, active high), `valid_in`, `mode[1:0]`, `filter_mode[1:0]`, `sobel_threshold[7:0]`, `R/G/B[7:0]`, `pixel_out[23:0]`, `valid_out`.

## Results

| Metric | Value |
|---|---|
| Target device | XC7A12TICSG325-1L (Artix-7) |
| LUT utilisation | 5.70% |
| Register utilisation | 1.88% |
| WNS | +0.878 ns (100 MHz constraint) |
| Setup / hold violations | 0 / 0 |
| Simulation tests | 6/6 pass |
| Pixel-level comparison vs Python model | 5/5 filtered modes, 0 mismatches |

Output images are in [`results/`](results/).

## Repository layout

```
IPL_PROJECT.srcs/
  sources_1/new/   RTL (image_processing_top, grayscale_stream, line_buffer_3x3,
                   convolution_engine, filter_stream)
  sim_1/new/       Testbenches
  constrs_1/new/   clock_constraints.xdc
IPL_PROJECT.xpr    Vivado project
python/            Image <-> memory-file conversion and output verification
results/           Output images for all six modes
```

`grayscale.v`, `sobel_operator.v` and `sobel_stream.v` are from earlier iterations and are not used in the final design.

## How to run

1. Open `IPL_PROJECT.xpr` in Vivado.
2. Convert the input image to a pixel memory file with `python/image_to_hex.py`, and update the path in the testbench to point to it.
3. Run behavioural simulation with `tb_image_processing_top` as the top. It writes one `*_output.mem` file per mode.
4. Convert outputs to images with `python/convert_outputs.py` and check them against the reference with `python/verify_outputs.py`.

## Author

Abhay K Pothnis, ECE, BNMIT. Internal guide: Dr. Smitha Gayathri D.
