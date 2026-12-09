import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:image/image.dart';

class BilinearInterpolation {
  double lerp(double s, double e, double t) {
    return s + (e - s) * t;
  }

  double blerp(
      double c00, double c10, double c01, double c11, double tx, double ty) {
    return lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty);
  }

  Image scale(Image src, double scaleX, double scaleY) {
    int newWidth = (src.width * scaleX).toInt();
    int newHeight = (src.height * scaleY).toInt();
    Image newImage = Image(newWidth, newHeight);

    for (int x = 0; x < newWidth; x++) {
      for (int y = 0; y < newHeight; y++) {
        double gx = (x / newWidth) * (src.width - 1);
        double gy = (y / newHeight) * (src.height - 1);
        int gxi = gx.toInt();
        int gyi = gy.toInt();
        int c00 = src.getPixel(gxi, gyi);
        int c10 = src.getPixel(gxi + 1, gyi);
        int c01 = src.getPixel(gxi, gyi + 1);
        int c11 = src.getPixel(gxi + 1, gyi + 1);
        int red = blerp(getRed(c00), getRed(c10), getRed(c01), getRed(c11),
                gx - gxi, gy - gyi)
            .toInt();
        int green = blerp(getGreen(c00), getGreen(c10), getGreen(c01),
                getGreen(c11), gx - gxi, gy - gyi)
            .toInt();
        int blue = blerp(getBlue(c00), getBlue(c10), getBlue(c01), getBlue(c11),
                gx - gxi, gy - gyi)
            .toInt();
        newImage.setPixelRgba(x, y, red, green, blue);
      }
    }
    return newImage;
  }
}

void main(List<String> args) {
  Image image = decodeImage(File('Lenna100.jpg').readAsBytesSync());
  BilinearInterpolation interpolator = BilinearInterpolation();
  Image result = interpolator.scale(image, 1.6, 1.6);
  File('Lenna100_larger.jpg').writeAsBytesSync(encodeJpg(result));
}
