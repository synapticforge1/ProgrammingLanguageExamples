// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for .NET 10, where System.Drawing.Bitmap needs an extra package. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
using System;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Text;

namespace BilinearInterpolation {
    // Note (Linux, macOS): System.Drawing.Bitmap works on Windows only, so this small class with the same names holds the pixels.
    class Bitmap {
        private readonly Color[] pixels;
        public int Width { get; }
        public int Height { get; }

        public Bitmap(int width, int height) {
            Width = width;
            Height = height;
            pixels = new Color[width * height];
        }

        public Color GetPixel(int x, int y) => pixels[y * Width + x];
        public void SetPixel(int x, int y, Color color) => pixels[y * Width + x] = color;

        // A plain-text PPM: P3, width, height, 255, then r g b per pixel.
        public static Bitmap FromFile(string name) {
            int[] v = File.ReadAllText(name).Split((char[])null, StringSplitOptions.RemoveEmptyEntries).Skip(1).Select(int.Parse).ToArray();
            Bitmap image = new Bitmap(v[0], v[1]);
            for (int i = 0; i < image.pixels.Length; i++) {
                image.pixels[i] = Color.FromArgb(v[3 + i * 3], v[4 + i * 3], v[5 + i * 3]);
            }
            return image;
        }

        public void Save(string name) {
            StringBuilder sb = new StringBuilder($"P3\n{Width} {Height}\n255\n");
            for (int i = 0; i < pixels.Length; i++) {
                sb.Append($"{pixels[i].R} {pixels[i].G} {pixels[i].B}").Append((i + 1) % Width == 0 ? '\n' : ' ');
            }
            File.WriteAllText(name, sb.ToString());
        }

        public int Checksum() {
            int total = 0;
            foreach (Color c in pixels) {
                foreach (int v in new int[] { c.R, c.G, c.B }) total = (total * 31 + v) % 1000003;
            }
            return total;
        }
    }

    class Program {
        private static float Lerp(float s, float e, float t) {
            return s + (e - s) * t;
        }

        private static float Blerp(float c00, float c10, float c01, float c11, float tx, float ty) {
            return Lerp(Lerp(c00, c10, tx), Lerp(c01, c11, tx), ty);
        }

        private static Bitmap Scale(Bitmap self, float scaleX, float scaleY) {
            int newWidth = (int)(self.Width * scaleX);
            int newHeight = (int)(self.Height * scaleY);
            Bitmap newImage = new Bitmap(newWidth, newHeight);

            for (int x = 0; x < newWidth; x++) {
                for (int y = 0; y < newHeight; y++) {
                    float gx = ((float)x) / newWidth * (self.Width - 1);
                    float gy = ((float)y) / newHeight * (self.Height - 1);
                    int gxi = (int)gx;
                    int gyi = (int)gy;
                    Color c00 = self.GetPixel(gxi, gyi);
                    Color c10 = self.GetPixel(gxi + 1, gyi);
                    Color c01 = self.GetPixel(gxi, gyi + 1);
                    Color c11 = self.GetPixel(gxi + 1, gyi + 1);

                    int red = (int)Blerp(c00.R, c10.R, c01.R, c11.R, gx - gxi, gy - gyi);
                    int green = (int)Blerp(c00.G, c10.G, c01.G, c11.G, gx - gxi, gy - gyi);
                    int blue = (int)Blerp(c00.B, c10.B, c01.B, c11.B, gx - gxi, gy - gyi);
                    Color rgb = Color.FromArgb(red, green, blue);
                    newImage.SetPixel(x, y, rgb);
                }
            }

            return newImage;
        }

        static void Main(string[] args) {
            Bitmap oi = Bitmap.FromFile("rsc/test_image.ppm");
            Bitmap result = Scale(oi, 1.6f, 1.6f);
            result.Save("test_image_larger.ppm");
            Console.WriteLine($"Wrote test_image_larger.ppm: {result.Width}x{result.Height}, checksum {result.Checksum()}");
        }
    }
}
