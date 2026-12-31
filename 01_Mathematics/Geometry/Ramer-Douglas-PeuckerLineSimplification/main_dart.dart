// Rosetta Code: Ramer-Douglas-Peucker line simplification - https://rosettacode.org/wiki/Ramer-Douglas-Peucker_line_simplification
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math';

// Whole numbers print without ".0", like main_py.py's json.dumps.
String fmt(double v) => v == v.truncateToDouble() ? v.toInt().toString() : v.toString();

double perpendicularDistance(List<double> point, List<double> start, List<double> end) {
  final dx = end[0] - start[0];
  final dy = end[1] - start[1];
  final mag = sqrt(dx * dx + dy * dy);
  if (mag > 0) {
    return ((point[1] - start[1]) * dx - (point[0] - start[0]) * dy).abs() / mag;
  }
  return 0.0;
}

// Returns the indices of the points kept between start and end.
List<int> simplifyDp(List<List<double>> coords, int start, int end, double tolerance) {
  var maxDistance = 0.0;
  var index = 0;
  for (var i = start + 1; i < end; i++) {
    final distance = perpendicularDistance(coords[i], coords[start], coords[end]);
    if (distance > maxDistance) {
      maxDistance = distance;
      index = i;
    }
  }
  if (maxDistance > tolerance) {
    final results1 = simplifyDp(coords, start, index, tolerance);
    final results2 = simplifyDp(coords, index, end, tolerance);
    // combine, removing the duplicate middle point
    return [...results1.sublist(0, results1.length - 1), ...results2];
  }
  return [start, end];
}

void main() {
  final coords = <List<double>>[
    [0, 0], [1, 0.1], [2, -0.1], [3, 5], [4, 6],
    [5, 7], [6, 8.1], [7, 9], [8, 9], [9, 9],
  ];
  final kept = simplifyDp(coords, 0, coords.length - 1, 1.0);
  final parts = kept.map((i) => '[${fmt(coords[i][0])}, ${fmt(coords[i][1])}]');
  print('LineString [${parts.join(', ')}]');
}
