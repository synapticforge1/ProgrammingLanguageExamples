// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
import java.awt.image.BufferedImage;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Scanner;

public class Main {
    /* gets the 'n'th byte of a 4-byte integer */
    private static int get(int self, int n) {
        return (self >> (n * 8)) & 0xFF;
    }

    private static float lerp(float s, float e, float t) {
        return s + (e - s) * t;
    }

    private static float blerp(final Float c00, float c10, float c01, float c11, float tx, float ty) {
        return lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty);
    }

    private static BufferedImage scale(BufferedImage self, float scaleX, float scaleY) {
        int newWidth = (int) (self.getWidth() * scaleX);
        int newHeight = (int) (self.getHeight() * scaleY);
        BufferedImage newImage = new BufferedImage(newWidth, newHeight, self.getType());
        for (int x = 0; x < newWidth; ++x) {
            for (int y = 0; y < newHeight; ++y) {
                float gx = ((float) x) / newWidth * (self.getWidth() - 1);
                float gy = ((float) y) / newHeight * (self.getHeight() - 1);
                int gxi = (int) gx;
                int gyi = (int) gy;
                int rgb = 0;
                int c00 = self.getRGB(gxi, gyi);
                int c10 = self.getRGB(gxi + 1, gyi);
                int c01 = self.getRGB(gxi, gyi + 1);
                int c11 = self.getRGB(gxi + 1, gyi + 1);
                for (int i = 0; i <= 2; ++i) {
                    float b00 = get(c00, i);
                    float b10 = get(c10, i);
                    float b01 = get(c01, i);
                    float b11 = get(c11, i);
                    int ble = ((int) blerp(b00, b10, b01, b11, gx - gxi, gy - gyi)) << (8 * i);
                    rgb = rgb | ble;
                }
                newImage.setRGB(x, y, rgb);
            }
        }
        return newImage;
    }

    /* a plain-text PPM: P3, width, height, 255, then r g b per pixel (ImageIO does not read this format) */
    private static BufferedImage readPpm(Path path) throws IOException {
        try (Scanner in = new Scanner(path)) {
            in.next("P3");
            BufferedImage image = new BufferedImage(in.nextInt(), in.nextInt(), BufferedImage.TYPE_INT_RGB);
            in.nextInt();
            for (int y = 0; y < image.getHeight(); ++y) {
                for (int x = 0; x < image.getWidth(); ++x) {
                    image.setRGB(x, y, in.nextInt() << 16 | in.nextInt() << 8 | in.nextInt());
                }
            }
            return image;
        }
    }

    private static void writePpm(BufferedImage image, Path path) throws IOException {
        StringBuilder sb = new StringBuilder();
        sb.append("P3\n").append(image.getWidth()).append(' ').append(image.getHeight()).append("\n255\n");
        for (int y = 0; y < image.getHeight(); ++y) {
            for (int x = 0; x < image.getWidth(); ++x) {
                int rgb = image.getRGB(x, y);
                if (x > 0) sb.append(' ');
                sb.append(get(rgb, 2)).append(' ').append(get(rgb, 1)).append(' ').append(get(rgb, 0));
            }
            sb.append('\n');
        }
        Files.writeString(path, sb);
    }

    private static int checksum(BufferedImage image) {
        int total = 0;
        for (int y = 0; y < image.getHeight(); ++y) {
            for (int x = 0; x < image.getWidth(); ++x) {
                for (int i = 2; i >= 0; --i) {
                    total = (total * 31 + get(image.getRGB(x, y), i)) % 1000003;
                }
            }
        }
        return total;
    }

    public static void main(String[] args) throws IOException {
        BufferedImage image = readPpm(Path.of("rsc/test_image.ppm"));
        BufferedImage image2 = scale(image, 1.6f, 1.6f);
        writePpm(image2, Path.of("test_image_larger.ppm"));
        System.out.println("Wrote test_image_larger.ppm: " + image2.getWidth() + "x" + image2.getHeight()
            + ", checksum " + checksum(image2));
    }
}
