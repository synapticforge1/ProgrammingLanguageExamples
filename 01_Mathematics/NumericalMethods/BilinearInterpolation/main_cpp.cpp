// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Transliterated from main_py.py (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
#include <algorithm>
#include <array>
#include <fstream>
#include <iostream>
#include <print>
#include <stdexcept>
#include <string>
#include <vector>

using Pixel = std::array<int, 3>;

struct Image {
    int width, height;
    std::vector<Pixel> pixels;

    Image(int w, int h) : width(w), height(h), pixels(w * h) {}
    Pixel& at(int x, int y) { return pixels[y * width + x]; }
    const Pixel& at(int x, int y) const { return pixels[y * width + x]; }

    // A plain-text PPM: P3, width, height, 255, then r g b per pixel.
    static Image open(const std::string& path) {
        std::ifstream in(path);
        std::string magic;
        int w = 0, h = 0, max = 0;
        in >> magic >> w >> h >> max;
        Image image(w, h);
        for (auto& p : image.pixels) in >> p[0] >> p[1] >> p[2];
        if (!in) throw std::runtime_error("cannot read " + path);
        return image;
    }

    void save(const std::string& path) const {
        std::ofstream out(path, std::ios::binary);
        out << "P3\n" << width << ' ' << height << "\n255\n";
        for (int y = 0; y < height; y++)
            for (int x = 0; x < width; x++) {
                const Pixel& p = at(x, y);
                out << p[0] << ' ' << p[1] << ' ' << p[2] << (x + 1 < width ? ' ' : '\n');
            }
    }

    int checksum() const {
        int total = 0;
        for (const auto& p : pixels)
            for (int v : p) total = (total * 31 + v) % 1000003;
        return total;
    }
};

double lerp(double s, double e, double t) { return s + (e - s) * t; }

double blerp(double c00, double c10, double c01, double c11, double tx, double ty) {
    return lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty);
}

Image scale(const Image& image, double scale_x, double scale_y) {
    const int width = image.width, height = image.height;
    const int new_width = static_cast<int>(width * scale_x);
    const int new_height = static_cast<int>(height * scale_y);
    Image new_image(new_width, new_height);

    for (int x = 0; x < new_width; x++) {
        for (int y = 0; y < new_height; y++) {
            const double gx = static_cast<double>(x) / new_width * (width - 1);
            const double gy = static_cast<double>(y) / new_height * (height - 1);
            const int gxi = static_cast<int>(gx);
            const int gyi = static_cast<int>(gy);

            const Pixel& c00 = image.at(gxi, gyi);
            const Pixel& c10 = image.at(std::min(gxi + 1, width - 1), gyi);
            const Pixel& c01 = image.at(gxi, std::min(gyi + 1, height - 1));
            const Pixel& c11 = image.at(std::min(gxi + 1, width - 1), std::min(gyi + 1, height - 1));

            for (int i = 0; i < 3; i++)
                new_image.at(x, y)[i] = static_cast<int>(blerp(c00[i], c10[i], c01[i], c11[i], gx - gxi, gy - gyi));
        }
    }
    return new_image;
}

int main() {
    const Image image = Image::open("rsc/test_image.ppm");
    const Image image2 = scale(image, 1.6, 1.6);
    image2.save("test_image_larger.ppm");
    std::println("Wrote test_image_larger.ppm: {}x{}, checksum {}", image2.width, image2.height, image2.checksum());
}
