
from PIL import Image
import os

# Vivado simulation output folder
folder = r"C:\Users\kiran\IPL_PROJECT_640x480\IPL_PROJECT.sim\sim_1\behav\xsim"

# Image dimensions
outputs = {
    "bypass_output.mem": (640, 480),
    "grayscale_output.mem": (640, 480),
    "gaussian_output.mem": (638, 478),
    "sharpen_output.mem": (638, 478),
    "laplacian_output.mem": (638, 478),
    "sobel_output.mem": (638, 478)
}

for filename, (width, height) in outputs.items():

    input_path = os.path.join(folder, filename)

    pixels = []

    with open(input_path, "r") as f:
        for line in f:
            value = line.strip()

            if value:
                rgb = int(value, 16)

                r = (rgb >> 16) & 255
                g = (rgb >> 8) & 255
                b = rgb & 255

                pixels.append((r, g, b))

    expected = width * height

    if len(pixels) != expected:
        print(f"ERROR: {filename}")
        print(f"Expected: {expected}, Found: {len(pixels)}")
        continue

    img = Image.new("RGB", (width, height))
    img.putdata(pixels)

    output_name = filename.replace(".mem", ".png")
    output_path = os.path.join(folder, output_name)

    img.save(output_path)

    print(f"Created: {output_name} ({width}x{height})")

print("\nAll image conversions completed!")
