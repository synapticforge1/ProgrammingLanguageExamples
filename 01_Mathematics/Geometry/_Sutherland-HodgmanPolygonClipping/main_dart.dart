// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

// 14 significant digits (D74; the values here are never exact ties), shortest form: Dart prints 1.0 and 0.5 like Python
String fmt(double x) => double.parse(x.toStringAsPrecision(14)).toString();

class SutherlandHodgman {
  final subject = <List<double>>[
    [50, 150], [200, 50], [350, 150], [350, 300], [250, 300], [200, 250], [150, 350], [100, 250], [100, 200]
  ];
  final clipper = <List<double>>[
    [100, 100], [300, 100], [300, 300], [100, 300]
  ];
  List<List<double>> result = [];

  SutherlandHodgman() {
    clipPolygon();
  }

  void clipPolygon() {
    result = List.of(subject);
    final lenClipper = clipper.length;
    for (var i = 0; i < lenClipper; i++) {
      final inputList = result;
      result = [];
      final lenInput = inputList.length;
      final a = clipper[(i + lenClipper - 1) % lenClipper];
      final b = clipper[i];
      for (var j = 0; j < lenInput; j++) {
        final p = inputList[(j + lenInput - 1) % lenInput];
        final q = inputList[j];
        if (isInside(a, b, q)) {
          if (!isInside(a, b, p)) {
            result.add(getIntersection(a, b, p, q));
          }
          result.add(q);
        } else if (isInside(a, b, p)) {
          result.add(getIntersection(a, b, p, q));
        }
      }
    }
  }

  bool isInside(List<double> a, List<double> b, List<double> c) =>
      (b[0] - a[0]) * (c[1] - a[1]) > (b[1] - a[1]) * (c[0] - a[0]);

  List<double> getIntersection(List<double> a, List<double> b, List<double> p, List<double> q) {
    final a1 = b[1] - a[1], b1 = a[0] - b[0];
    final c1 = a1 * a[0] + b1 * a[1];
    final a2 = q[1] - p[1], b2 = p[0] - q[0];
    final c2 = a2 * p[0] + b2 * p[1];
    final d = a1 * b2 - a2 * b1;
    return [(b2 * c1 - b1 * c2) / d, (a1 * c2 - a2 * c1) / d];
  }
}

// hundredths as an integer, so every language writes the same text: 116.67
String svgNum(double x) {
  final n = (x * 100 + 0.5).floor();
  return '${n ~/ 100}.${(n % 100).toString().padLeft(2, '0')}';
}

String toSvgPath(List<List<double>> points) {
  final parts = <String>[];
  for (var i = 0; i < points.length; i++) {
    parts.add('${i == 0 ? 'M' : 'L'} ${svgNum(points[i][0])} ${svgNum(points[i][1])}');
  }
  return '${parts.join(' ')} Z';
}

void main() {
  final sh = SutherlandHodgman();
  print('Clipped polygon:');
  for (final p in sh.result) {
    print('(${fmt(p[0])}, ${fmt(p[1])})');
  }
  final lines = [
    '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400" viewBox="0 0 400 400">',
    '<rect width="400" height="400" fill="white"/>',
    '<path d="${toSvgPath(sh.subject)}" fill="none" stroke="blue" stroke-width="2"/>',
    '<path d="${toSvgPath(sh.clipper)}" fill="none" stroke="red" stroke-width="2"/>',
    '<path d="${toSvgPath(sh.result)}" fill="green" fill-opacity="0.4" stroke="green" stroke-width="1"/>',
    '</svg>',
  ];
  File('plot.svg').writeAsStringSync('${lines.join('\n')}\n');
  print('Wrote plot.svg');
}
