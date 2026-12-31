# Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D84): reads the plain-text PPM rsc/test_image.ppm (20x20, made for this collection) instead of a JPEG and writes test_image_larger.ppm; the small Image class replaces PIL and numpy, and the printed line gives the size and a checksum of all output values.
# The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and int() cuts the same everywhere.
import os 

class Image:
    def __init__(self, size):
        self.size = size
        self.pixels = [(0, 0, 0)] * (size[0] * size[1])

    def getpixel(self, xy):
        return self.pixels[xy[1] * self.size[0] + xy[0]]

    def putpixel(self, xy, rgb):
        self.pixels[xy[1] * self.size[0] + xy[0]] = rgb

    @staticmethod
    def open(path):
        with open(path) as f:
            fields = f.read().split()  # P3, width, height, 255, then r g b per pixel
        image = Image((int(fields[1]), int(fields[2])))
        values = [int(v) for v in fields[4:]]
        image.pixels = [tuple(values[i:i + 3]) for i in range(0, len(values), 3)]
        return image

    def save(self, path):
        width, height = self.size
        with open(path, "w", newline="\n") as f:
            f.write(f"P3\n{width} {height}\n255\n")
            for y in range(height):
                row = self.pixels[y * width:(y + 1) * width]
                f.write(" ".join(f"{r} {g} {b}" for r, g, b in row) + "\n")

    def checksum(self):
        total = 0
        for rgb in self.pixels:
            for v in rgb:
                total = (total * 31 + v) % 1000003
        return total

def get(self, n):
    return (self >> (n * 8)) & 0xFF

def lerp(s, e, t):
    return s + (e - s) * t

def blerp(c00, c10, c01, c11, tx, ty):
    return lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty)

def scale(image, scale_x, scale_y):
    width, height = image.size
    new_width = int(width * scale_x)
    new_height = int(height * scale_y)
    new_image = Image((new_width, new_height))
    
    for x in range(new_width):
        for y in range(new_height):
            gx = x / new_width * (width - 1)
            gy = y / new_height * (height - 1)
            gxi = int(gx)
            gyi = int(gy)
            
            c00 = image.getpixel((gxi, gyi))
            c10 = image.getpixel((min(gxi + 1, width - 1), gyi))
            c01 = image.getpixel((gxi, min(gyi + 1, height - 1)))
            c11 = image.getpixel((min(gxi + 1, width - 1), min(gyi + 1, height - 1)))
            
            rgb = [0, 0, 0]
            for i in range(3):
                b00 = c00[i]
                b10 = c10[i]
                b01 = c01[i]
                b11 = c11[i]
                rgb[i] = int(blerp(b00, b10, b01, b11, gx - gxi, gy - gyi))
            
            new_image.putpixel((x, y), tuple(rgb))
    
    return new_image

if __name__ == "__main__":
    cwd = os.path.dirname(os.path.abspath(__file__))
    #print(cwd)
    image = Image.open(cwd+'/rsc/test_image.ppm')
    image2 = scale(image, 1.6, 1.6)
    image2.save(cwd+'/test_image_larger.ppm')
    width, height = image2.size
    print(f"Wrote test_image_larger.ppm: {width}x{height}, checksum {image2.checksum()}")
