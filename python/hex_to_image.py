
from PIL import Image

width = 126
height = 126

input_file = "../Output/sobel_output.mem"

with open(input_file, "r") as f:
    pixels = [
        int(line.strip(), 16) & 0xFF
        for line in f if line.strip()
    ]

if len(pixels) != width * height:
    raise ValueError(
        f"Expected {width * height} pixels, got {len(pixels)}"
    )

img = Image.new("L", (width, height))
img.putdata(pixels)

img.save("../Output/sobel_output.png")

print("Sobel edge image reconstructed successfully!")
print("Dimensions:", width, "x", height)
print("Pixels:", len(pixels))
