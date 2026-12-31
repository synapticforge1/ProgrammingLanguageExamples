// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
class Image {
    public int width;
    public int height;
    public int[,] pixels;  // [pixel, colour]

    public Image(int width, int height) {
        this.width = width;
        this.height = height;
        pixels = new int[width * height, 3];
    }

    // A plain-text PPM: P3, width, height, 255, then r g b per pixel.
    public static Image open(string path) throws FileError {
        string text;
        FileUtils.get_contents(path, out text);
        string[] fields = Regex.split_simple("\\s+", text.strip());
        var image = new Image(int.parse(fields[1]), int.parse(fields[2]));
        for (int p = 0; p < image.width * image.height; p++)
            for (int i = 0; i < 3; i++)
                image.pixels[p, i] = int.parse(fields[4 + p * 3 + i]);
        return image;
    }

    public int get_pixel(int x, int y, int i) {
        return pixels[y * width + x, i];
    }

    public void put_pixel(int x, int y, int i, int v) {
        pixels[y * width + x, i] = v;
    }

    public void save(string path) throws FileError {
        var sb = new StringBuilder("P3\n%d %d\n255\n".printf(width, height));
        for (int p = 0; p < width * height; p++) {
            sb.append("%d %d %d".printf(pixels[p, 0], pixels[p, 1], pixels[p, 2]));
            sb.append_c((p + 1) % width == 0 ? '\n' : ' ');
        }
        FileUtils.set_contents(path, sb.str);
    }

    public int checksum() {
        int total = 0;
        foreach (int v in pixels) total = (total * 31 + v) % 1000003;
        return total;
    }
}

double lerp(double s, double e, double t) {
    return s + (e - s) * t;
}

double blerp(double c00, double c10, double c01, double c11, double tx, double ty) {
    return lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty);
}

Image scale(Image image, double scale_x, double scale_y) {
    int width = image.width, height = image.height;
    int new_width = (int) (width * scale_x);
    int new_height = (int) (height * scale_y);
    var new_image = new Image(new_width, new_height);

    for (int x = 0; x < new_width; x++) {
        for (int y = 0; y < new_height; y++) {
            double gx = (double) x / new_width * (width - 1);
            double gy = (double) y / new_height * (height - 1);
            int gxi = (int) gx;
            int gyi = (int) gy;
            int gxn = int.min(gxi + 1, width - 1);
            int gyn = int.min(gyi + 1, height - 1);

            for (int i = 0; i < 3; i++) {
                double b00 = image.get_pixel(gxi, gyi, i);
                double b10 = image.get_pixel(gxn, gyi, i);
                double b01 = image.get_pixel(gxi, gyn, i);
                double b11 = image.get_pixel(gxn, gyn, i);
                new_image.put_pixel(x, y, i, (int) blerp(b00, b10, b01, b11, gx - gxi, gy - gyi));
            }
        }
    }
    return new_image;
}

int main() {
    try {
        var image = Image.open("rsc/test_image.ppm");
        var image2 = scale(image, 1.6, 1.6);
        image2.save("test_image_larger.ppm");
        print("Wrote test_image_larger.ppm: %dx%d, checksum %d\n", image2.width, image2.height, image2.checksum());
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
        return 1;
    }
    return 0;
}
