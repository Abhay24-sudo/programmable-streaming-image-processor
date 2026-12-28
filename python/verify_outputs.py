
import numpy as np
import os

# File locations
input_file = r"C:\Users\kiran\OneDrive\Desktop\IMAGE_PROC_PROJECT\Python\pixel_rgb_640x480.mem"

output_folder = r"C:\Users\kiran\IPL_PROJECT_640x480\IPL_PROJECT.sim\sim_1\behav\xsim"

WIDTH = 640
HEIGHT = 480
SOBEL_THRESHOLD = 160


def read_mem(path):
    with open(path, "r") as f:
        values = [
            int(line.strip(), 16)
            for line in f
            if line.strip()
        ]

    return np.array(values, dtype=np.uint32)


def extract_gray(values):
    r = (values >> 16) & 255
    g = (values >> 8) & 255
    b = values & 255

    return (
        (77 * r + 150 * g + 29 * b) >> 8
    ).astype(np.int32)


def compare(name, expected, filename):
    actual_rgb = read_mem(
        os.path.join(output_folder, filename)
    )

    actual_r = (actual_rgb >> 16) & 255
    actual_g = (actual_rgb >> 8) & 255
    actual_b = actual_rgb & 255

    expected = expected.reshape(-1)

    if len(actual_rgb) != len(expected):
        print(f"{name}: FAIL - Pixel count mismatch")
        print(f"Expected: {len(expected)}")
        print(f"Actual: {len(actual_rgb)}")
        return

    channel_match = (
        np.array_equal(actual_r, actual_g)
        and np.array_equal(actual_g, actual_b)
    )

    mismatches = np.count_nonzero(
        actual_r != expected
    )

    if mismatches == 0 and channel_match:
        print(f"{name}: PASS - Exact pixel match")
    else:
        print(f"{name}: FAIL")
        print(f"Mismatched pixels: {mismatches}")
        print(f"RGB channels identical: {channel_match}")


# Load original RGB image
rgb = read_mem(input_file)

if len(rgb) != WIDTH * HEIGHT:
    raise ValueError("Input image pixel count is incorrect")

gray = extract_gray(rgb).reshape(HEIGHT, WIDTH)

# Prepare 3x3 image windows
a = gray[:-2, :-2]
b = gray[:-2, 1:-1]
c = gray[:-2, 2:]

d = gray[1:-1, :-2]
e = gray[1:-1, 1:-1]
f = gray[1:-1, 2:]

g = gray[2:, :-2]
h = gray[2:, 1:-1]
i = gray[2:, 2:]

# Gaussian filter
gaussian_sum = (
    a + 2*b + c +
    2*d + 4*e + 2*f +
    g + 2*h + i
)

gaussian = np.clip(
    gaussian_sum // 16, 0, 255
)

# Sharpen filter
sharpen_sum = (
    5*e - b - d - f - h
)

sharpen = np.clip(
    sharpen_sum, 0, 255
)

# Laplacian filter
laplacian_sum = (
    4*e - b - d - f - h
)

laplacian = np.clip(
    np.abs(laplacian_sum), 0, 255
)

# Sobel filter
gx = (
    (c - a) +
    2*(f - d) +
    (i - g)
)

gy = (
    -(a + 2*b + c) +
    (g + 2*h + i)
)

sobel_magnitude = (
    np.abs(gx) + np.abs(gy)
)

sobel = np.where(
    sobel_magnitude >= SOBEL_THRESHOLD,
    255,
    0
)

print("\n--- PIXEL-BY-PIXEL VERIFICATION ---")

compare(
    "GRAYSCALE",
    gray,
    "grayscale_output.mem"
)

compare(
    "GAUSSIAN",
    gaussian,
    "gaussian_output.mem"
)

compare(
    "SHARPEN",
    sharpen,
    "sharpen_output.mem"
)

compare(
    "LAPLACIAN",
    laplacian,
    "laplacian_output.mem"
)

compare(
    "SOBEL",
    sobel,
    "sobel_output.mem"
)

print("\nVerification completed!")
