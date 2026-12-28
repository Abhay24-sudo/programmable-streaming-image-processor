
from PIL import Image

# Load original input image without resizing
img = Image.open("input.jpg").convert("RGB")

width, height = img.size

# Verify original image dimensions
if (width, height) != (640, 480):
    raise ValueError(
        f"Expected 640x480 image, but got {width}x{height}"
    )

pixels = list(img.getdata())

# Store RGB pixels in hexadecimal format
with open("pixel_rgb_640x480.mem", "w") as f:
    for r, g, b in pixels:
        pixel = (r << 16) | (g << 8) | b
        f.write(f"{pixel:06X}\n")

print("Image conversion completed!")
print("Width:", width)
print("Height:", height)
print("Total pixels:", len(pixels))
print("Output file: pixel_rgb_640x480.mem")
