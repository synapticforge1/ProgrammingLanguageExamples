import 'dart:io';
import 'dart:math' as math;
import 'package:image/image.dart' as img;

void main() {
  var points = List<math.Point<int>>.filled(404, math.Point(0, 0));
  int i = 0;
  for (int y = -15; y <= 15; y++) {
    for (int x = -15; x <= 15 && i < 404; x++) {
      var c = math.sqrt(x * x + y * y);
      if (10 <= c && c <= 15) {
        points[i++] = math.Point(x, y);
      }
    }
  }
  var bm = img.Image(600, 600);
  var magenta = img.getColor(255, 0, 255);
  var r = math.Random();
  for (int count = 0; count < 100; count++) {
    var p = points[r.nextInt(404)];
    img.fillEllipse(bm, 290 + 19 * p.x, 290 + 19 * p.y, 5, 5, magenta);
  }
  const String filename = 'Constrained Random Circle.png';
  File(filename).writeAsBytesSync(img.encodePng(bm));
  Process.start('xdg-open', [
    filename
  ]); // 'xdg-open' for Linux, 'open' for macOS, 'explorer' for Windows
}
