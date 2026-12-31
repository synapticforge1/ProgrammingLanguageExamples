// Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Vector2 {
  final double x;
  final double y;
  const Vector2(this.x, this.y);
}

double dot(Vector2 v1, Vector2 v2) => v1.x * v2.x + v1.y * v2.y;

List<Vector2> getAxes(List<List<double>> poly) {
  final axes = <Vector2>[];
  for (var i = 0; i < poly.length; i++) {
    final v1 = poly[i];
    final j = (i + 1 == poly.length) ? 0 : i + 1;
    final v2 = poly[j];
    final edge = Vector2(v1[0] - v2[0], v1[1] - v2[1]);
    axes.add(Vector2(-edge.y, edge.x));
  }
  return axes;
}

List<double> projectOntoAxis(List<List<double>> poly, Vector2 axis) {
  var minProj = dot(axis, Vector2(poly[0][0], poly[0][1]));
  var maxProj = minProj;
  for (var i = 1; i < poly.length; i++) {
    final p = dot(axis, Vector2(poly[i][0], poly[i][1]));
    if (p < minProj) {
      minProj = p;
    } else if (p > maxProj) {
      maxProj = p;
    }
  }
  return [minProj, maxProj];
}

bool projectionsOverlap(List<double> proj1, List<double> proj2) {
  if (proj1[1] < proj2[0] || proj2[1] < proj1[0]) return false;
  return true;
}

bool polygonsOverlap(List<List<double>> poly1, List<List<double>> poly2) {
  final axes = getAxes(poly1) + getAxes(poly2);
  for (final axis in axes) {
    final proj1 = projectOntoAxis(poly1, axis);
    final proj2 = projectOntoAxis(poly2, axis);
    if (!projectionsOverlap(proj1, proj2)) return false;
  }
  return true;
}

String polyStr(List<List<double>> poly) =>
    '{' + poly.map((p) => '{${p[0].toInt()}, ${p[1].toInt()}}').join(', ') + '}';

void report(String n1, List<List<double>> p1, String n2, List<List<double>> p2) {
  final r = polygonsOverlap(p1, p2) ? 'True' : 'False';
  print('$n1 = ${polyStr(p1)}, \n$n2 = ${polyStr(p2)} \n=> $n1 and $n2 overlap? $r\n');
}

void main() {
  final poly1 = [[0.0, 0.0], [0.0, 2.0], [1.0, 4.0], [2.0, 2.0], [2.0, 0.0]];
  final poly2 = [[4.0, 0.0], [4.0, 2.0], [5.0, 4.0], [6.0, 2.0], [6.0, 0.0]];
  final poly3 = [[1.0, 0.0], [1.0, 2.0], [5.0, 4.0], [9.0, 2.0], [9.0, 0.0]];

  report('poly1', poly1, 'poly2', poly2);
  report('poly1', poly1, 'poly3', poly3);
  report('poly2', poly2, 'poly3', poly3);
}
