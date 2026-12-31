# Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
# The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.


struct Image(Copyable, Movable):
    var width: Int
    var height: Int
    var pixels: List[List[Int]]

    def __init__(out self, width: Int, height: Int):
        self.width = width
        self.height = height
        self.pixels = List[List[Int]]()
        for _ in range(width * height):
            self.pixels.append([0, 0, 0])

    def get_pixel(self, x: Int, y: Int) -> List[Int]:
        return self.pixels[y * self.width + x].copy()

    def put_pixel(mut self, x: Int, y: Int, var rgb: List[Int]):
        self.pixels[y * self.width + x] = rgb^

    def save(self, path: String) raises:
        var out = String("P3\n{} {}\n255\n").format(self.width, self.height)
        for y in range(self.height):
            var row = List[Int]()
            for x in range(self.width):
                row.extend(self.get_pixel(x, y))
            out += " ".join(row) + "\n"
        with open(path, "w") as f:
            f.write(out)

    def checksum(self) -> Int:
        var total = 0
        for rgb in self.pixels:
            for v in rgb:
                total = (total * 31 + v) % 1000003
        return total


def open_image(path: String) raises -> Image:
    """Read a plain-text PPM: P3, width, height, 255, then r g b per pixel."""
    var text: String
    with open(path, "r") as f:
        text = f.read()
    var fields = text.split()
    var image = Image(Int(fields[1]), Int(fields[2]))
    for p in range(image.width * image.height):
        for i in range(3):
            image.pixels[p][i] = Int(fields[4 + p * 3 + i])
    return image^


def lerp(s: Float64, e: Float64, t: Float64) -> Float64:
    return s + (e - s) * t


def blerp(c00: Float64, c10: Float64, c01: Float64, c11: Float64, tx: Float64, ty: Float64) -> Float64:
    return lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty)


def scale(image: Image, scale_x: Float64, scale_y: Float64) -> Image:
    var width = image.width
    var height = image.height
    var new_width = Int(Float64(width) * scale_x)
    var new_height = Int(Float64(height) * scale_y)
    var new_image = Image(new_width, new_height)

    for x in range(new_width):
        for y in range(new_height):
            var gx = Float64(x) / Float64(new_width) * Float64(width - 1)
            var gy = Float64(y) / Float64(new_height) * Float64(height - 1)
            var gxi = Int(gx)
            var gyi = Int(gy)

            var c00 = image.get_pixel(gxi, gyi)
            var c10 = image.get_pixel(min(gxi + 1, width - 1), gyi)
            var c01 = image.get_pixel(gxi, min(gyi + 1, height - 1))
            var c11 = image.get_pixel(min(gxi + 1, width - 1), min(gyi + 1, height - 1))

            var rgb: List[Int] = [0, 0, 0]
            for i in range(3):
                var b00 = Float64(c00[i])
                var b10 = Float64(c10[i])
                var b01 = Float64(c01[i])
                var b11 = Float64(c11[i])
                rgb[i] = Int(blerp(b00, b10, b01, b11, gx - Float64(gxi), gy - Float64(gyi)))
            new_image.put_pixel(x, y, rgb^)
    return new_image^


def main() raises:
    var image = open_image("rsc/test_image.ppm")
    var image2 = scale(image, 1.6, 1.6)
    image2.save("test_image_larger.ppm")
    print("Wrote test_image_larger.ppm: {}x{}, checksum {}".format(image2.width, image2.height, image2.checksum()))
