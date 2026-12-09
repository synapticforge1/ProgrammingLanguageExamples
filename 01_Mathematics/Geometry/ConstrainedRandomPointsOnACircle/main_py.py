# /// script
# dependencies = [
#     "pillow>=12.0.0",
# ]
# ///
import math
import random
from PIL import Image, ImageDraw # type: ignore
import os

if __name__ == "__main__":
    points = []
    for y in range(-15, 16):
        for x in range(-15, 16):
            c = math.sqrt(x * x + y * y)
            if 10.0 <= c <= 15.0:
                points.append((x, y))

    img = Image.new('RGBA', (600, 600), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    for _ in range(100):
        x, y = random.choice(points)
        draw.ellipse([290 + 19 * x, 290 + 19 * y, 300 + 19 * x, 300 + 19 * y], fill='magenta')

    cwd = os.path.dirname(os.path.abspath(__file__))
    filename = cwd + "/rsc/Constrained Random Circle_py.png"
    img.save(filename)