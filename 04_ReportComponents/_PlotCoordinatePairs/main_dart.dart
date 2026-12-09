// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void main() {
  final x = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
  // y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
  final y10 = [27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800];
  final px = [for (final xi in x) 40 + 36 * xi];
  final py = [for (final yi in y10) 260 - (yi * 12 + 50) ~/ 100];
  final lines = <String>[
    '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="300" viewBox="0 0 400 300">',
    '<rect width="400" height="300" fill="white"/>',
    '<line x1="40" y1="260" x2="380" y2="260" stroke="black"/>',
    '<line x1="40" y1="260" x2="40" y2="20" stroke="black"/>',
  ];
  for (final xi in x) {
    lines.add('<text x="${40 + 36 * xi}" y="276" font-size="11" text-anchor="middle">$xi</text>');
  }
  for (var v = 0; v <= 200; v += 50) {
    lines.add('<text x="34" y="${260 - v * 12 ~/ 10 + 4}" font-size="11" text-anchor="end">$v</text>');
  }
  final points = [for (var i = 0; i < x.length; i++) '${px[i]},${py[i]}'].join(' ');
  lines.add('<polyline fill="none" stroke="blue" points="$points"/>');
  for (var i = 0; i < x.length; i++) {
    lines.add('<circle cx="${px[i]}" cy="${py[i]}" r="3" fill="red"/>');
  }
  lines.add('</svg>');
  File('plot.svg').writeAsStringSync('${lines.join('\n')}\n');
  print('Wrote plot.svg with ${x.length} points');
}
