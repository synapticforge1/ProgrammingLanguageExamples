import math
import random
from PIL import Image, ImageDraw

points = []
i = 0
for y in range(-15, 16):
    for x in range(-15, 16):
        if i < 404:
            c = math.sqrt(x * x + y * y)
            if 10 <= c <= 15:
                points.append((x, y))
                i += 1

bm = Image.new('RGB', (600, 600), (255, 255, 255))
g = ImageDraw.Draw(bm)
brush = (255, 0, 255)  # Magenta

for count in range(100):
    p = points[random.randint(0, 403)]
    g.ellipse((290 + 19 * p[0], 290 + 19 * p[1], 300 + 19 * p[0], 300 + 19 * p[1]), fill=brush)

filename = "Constrained Random Circle.png"
bm.save(filename)
bm.show()