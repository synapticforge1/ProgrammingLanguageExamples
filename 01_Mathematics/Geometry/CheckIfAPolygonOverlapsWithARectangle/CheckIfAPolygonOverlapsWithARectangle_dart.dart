import 'dart:math';

class Vector2 {
  double x;
  double y;

  Vector2(this.x, this.y);

  double dot(Vector2 other) {
    return x * other.x + y * other.y;
  }
}

class Projection {
  double min;
  double max;

  Projection(this.min, this.max);
}

class Rectangle {
  double x;
  double y;
  double w;
  double h;

  Rectangle(this.x, this.y, this.w, this.h);
}

List<Vector2> getAxes(List<List<double>> poly) {
  List<Vector2> axes = [];
  for (int i = 0; i < poly.length; ++i) {
    Vector2 vector1 = Vector2(poly[i][0], poly[i][1]);
    int j = (i + 1 == poly.length) ? 0 : i + 1;
    Vector2 vector2 = Vector2(poly[j][0], poly[j][1]);
    Vector2 edge = Vector2(vector1.x - vector2.x, vector1.y - vector2.y);
    axes.add(Vector2(-edge.y, edge.x));
  }
  return axes;
}

Projection projectOntoAxis(List<List<double>> poly, Vector2 axis) {
  Vector2 vector0 = Vector2(poly[0][0], poly[0][1]);
  double minv = axis.dot(vector0);
  double maxv = minv;
  for (int i = 1; i < poly.length; ++i) {
    Vector2 vector = Vector2(poly[i][0], poly[i][1]);
    double p = axis.dot(vector);
    minv = min(p, minv);
    maxv = max(p, maxv);
  }
  return Projection(minv, maxv);
}

bool projectionsOverlap(Projection proj1, Projection proj2) {
  return !(proj1.max < proj2.min || proj2.max < proj1.min);
}

List<List<double>> rectToPolygon(Rectangle r) {
  return [
    [r.x, r.y],
    [r.x, r.y + r.h],
    [r.x + r.w, r.y + r.h],
    [r.x + r.w, r.y]
  ];
}

bool polygonOverlapsRect(List<List<double>> poly1, Rectangle rect) {
  List<Vector2> axes1 = getAxes(poly1);
  List<List<double>> poly2 = rectToPolygon(rect);
  List<Vector2> axes2 = getAxes(poly2);

  for (Vector2 axis in axes1) {
    Projection proj1 = projectOntoAxis(poly1, axis);
    Projection proj2 = projectOntoAxis(poly2, axis);
    if (!projectionsOverlap(proj1, proj2)) return false;
  }

  for (Vector2 axis in axes2) {
    Projection proj1 = projectOntoAxis(poly1, axis);
    Projection proj2 = projectOntoAxis(poly2, axis);
    if (!projectionsOverlap(proj1, proj2)) return false;
  }

  return true;
}

void printPoly(List<List<double>> poly) {
  print(poly.map((vertex) => "{${vertex[0]}, ${vertex[1]}}").join(', '));
}

void main() {
  List<List<double>> poly = [
    [0, 0],
    [0, 2],
    [1, 4],
    [2, 2],
    [2, 0]
  ];
  Rectangle rect1 = Rectangle(4, 0, 2, 2);
  Rectangle rect2 = Rectangle(1, 0, 8, 2);

  print("poly  = ");
  printPoly(poly);
  print("rect1 = {${rect1.x}, ${rect1.y}, ${rect1.w}, ${rect1.h}} => ");
  printPoly(rectToPolygon(rect1));
  print("rect2 = {${rect2.x}, ${rect2.y}, ${rect2.w}, ${rect2.h}} => ");
  printPoly(rectToPolygon(rect2));
  print("");

  print("poly and rect1 overlap? ${polygonOverlapsRect(poly, rect1)}");
  print("poly and rect2 overlap? ${polygonOverlapsRect(poly, rect2)}");
}
