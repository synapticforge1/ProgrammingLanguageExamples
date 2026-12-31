// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
import 'dart:io';
import 'dart:math';

class Image {
  final int width, height;
  final List<List<int>> pixels;

  Image(this.width, this.height)
      : pixels = List.generate(width * height, (_) => [0, 0, 0]);

  /// A plain-text PPM: P3, width, height, 255, then r g b per pixel.
  factory Image.open(String path) {
    final fields = File(path).readAsStringSync().trim().split(RegExp(r'\s+'));
    final values = fields.skip(1).map(int.parse).toList();
    final image = Image(values[0], values[1]);
    for (var i = 0; i < image.pixels.length; i++) {
      image.pixels[i] = values.sublist(3 + i * 3, 6 + i * 3);
    }
    return image;
  }

  List<int> getPixel(int x, int y) => pixels[y * width + x];
  void putPixel(int x, int y, List<int> rgb) => pixels[y * width + x] = rgb;

  void save(String path) {
    final out = StringBuffer('P3\n$width $height\n255\n');
    for (var y = 0; y < height; y++) {
      final row = pixels.sublist(y * width, (y + 1) * width);
      out.write('${row.map((p) => p.join(' ')).join(' ')}\n');
    }
    File(path).writeAsStringSync(out.toString());
  }

  int checksum() => pixels
      .expand((p) => p)
      .fold(0, (total, v) => (total * 31 + v) % 1000003);
}

double lerp(num s, num e, double t) => s + (e - s) * t;

double blerp(int c00, int c10, int c01, int c11, double tx, double ty) =>
    lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty);

Image scale(Image image, double scaleX, double scaleY) {
  final width = image.width, height = image.height;
  final newWidth = (width * scaleX).toInt();
  final newHeight = (height * scaleY).toInt();
  final newImage = Image(newWidth, newHeight);

  for (var x = 0; x < newWidth; x++) {
    for (var y = 0; y < newHeight; y++) {
      final gx = x / newWidth * (width - 1);
      final gy = y / newHeight * (height - 1);
      final gxi = gx.toInt();
      final gyi = gy.toInt();

      final c00 = image.getPixel(gxi, gyi);
      final c10 = image.getPixel(min(gxi + 1, width - 1), gyi);
      final c01 = image.getPixel(gxi, min(gyi + 1, height - 1));
      final c11 =
          image.getPixel(min(gxi + 1, width - 1), min(gyi + 1, height - 1));

      newImage.putPixel(x, y, [
        for (var i = 0; i < 3; i++)
          blerp(c00[i], c10[i], c01[i], c11[i], gx - gxi, gy - gyi).toInt()
      ]);
    }
  }
  return newImage;
}

void main() {
  final image = Image.open('rsc/test_image.ppm');
  final image2 = scale(image, 1.6, 1.6);
  image2.save('test_image_larger.ppm');
  print('Wrote test_image_larger.ppm: ${image2.width}x${image2.height}, '
      'checksum ${image2.checksum()}');
}
