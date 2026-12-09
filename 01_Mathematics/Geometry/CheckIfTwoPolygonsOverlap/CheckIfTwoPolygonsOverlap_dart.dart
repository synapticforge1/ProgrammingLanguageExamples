class Vector2 {
  double x;
  double y;

  Vector2(this.x, this.y);

  @override
  String toString() => '{$x, $y}';
}

class Projection {
  double min;
  double max;

  Projection(this.min, this.max);
}

double dot(Vector2 v1, Vector2 v2) {
  return v1.x * v2.x + v1.y * v2.y;
}

void getAxes(List<List<double>> poly, List<Vector2> axes) {
  for (int i = 0; i < poly.length; ++i) {
    var vector1 = Vector2(poly[i][0], poly[i][1]);
    int j = (i + 1 == poly.length) ? 0 : i + 1;
    var vector2 = Vector2(poly[j][0], poly[j][1]);
    var edge = Vector2(vector1.x - vector2.x, vector1.y - vector2.y);
    axes[i] = Vector2(-edge.y, edge.x);
  }
}

Projection projectOntoAxis(List<List<double>> poly, Vector2 axis) {
  var vector0 = Vector2(poly[0][0], poly[0][1]);
  double min = dot(axis, vector0);
  double max = min;
  for (int i = 1; i < poly.length; ++i) {
    var vector = Vector2(poly[i][0], poly[i][1]);
    double p = dot(axis, vector);
    if (p < min) {
      min = p;
    } else if (p > max) {
      max = p;
    }
  }
  return Projection(min, max);
}

bool projectionsOverlap(Projection proj1, Projection proj2) {
  if (proj1.max < proj2.min) return false;
  if (proj2.max < proj1.min) return false;
  return true;
}

bool polygonsOverlap(List<List<double>> poly1, List<List<double>> poly2) {
  List<Vector2> axes1 = List.generate(poly1.length, (_) => Vector2(0, 0));
  List<Vector2> axes2 = List.generate(poly2.length, (_) => Vector2(0, 0));
  getAxes(poly1, axes1);
  getAxes(poly2, axes2);
  for (var axis in axes1) {
    var proj1 = projectOntoAxis(poly1, axis);
    var proj2 = projectOntoAxis(poly2, axis);
    if (!projectionsOverlap(proj1, proj2)) return false;
  }
  for (var axis in axes2) {
    var proj1 = projectOntoAxis(poly1, axis);
    var proj2 = projectOntoAxis(poly2, axis);
    if (!projectionsOverlap(proj1, proj2)) return false;
  }
  return true;
}

void printPoly(List<List<double>> poly) {
  var buffer = StringBuffer('{ ');
  for (int i = 0; i < poly.length; ++i) {
    buffer.write('{${poly[i][0]}, ${poly[i][1]}}');
    if (i < poly.length - 1) buffer.write(', ');
  }
  buffer.write(' }');
  print(buffer.toString());
}

void main() {
  var poly1 = [
    [0.0, 0.0],
    [0.0, 2.0],
    [1.0, 4.0],
    [2.0, 2.0],
    [2.0, 0.0]
  ];
  var poly2 = [
    [4.0, 0.0],
    [4.0, 2.0],
    [5.0, 4.0],
    [6.0, 2.0],
    [6.0, 0.0]
  ];
  var poly3 = [
    [1.0, 0.0],
    [1.0, 2.0],
    [5.0, 4.0],
    [9.0, 2.0],
    [9.0, 0.0]
  ];
  print('poly1 = ');
  printPoly(poly1);
  print('poly2 = ');
  printPoly(poly2);
  print('poly3 = ');
  printPoly(poly3);
  print('\n');
  print('poly1 and poly2 overlap? ${polygonsOverlap(poly1, poly2)}');
  print('poly1 and poly3 overlap? ${polygonsOverlap(poly1, poly3)}');
  print('poly2 and poly3 overlap? ${polygonsOverlap(poly2, poly3)}');
}
