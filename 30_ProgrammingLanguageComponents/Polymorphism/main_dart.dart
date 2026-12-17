// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Point {
  double x, y;
  Point([this.x = 0, this.y = 0]);
  Point.copy(Point p) : this(p.x, p.y);
  double getX() => x;
  double getY() => y;
  void setX(double x) { this.x = x; }
  void setY(double y) { this.y = y; }
  void printIt() => print('<Point x: ${x.toStringAsFixed(6)} y: ${y.toStringAsFixed(6)}>');
}

class Circle extends Point {
  double r;
  Circle([double x = 0, double y = 0, this.r = 1]) : super(x, y);
  Circle.fromPoint(Point p, [this.r = 1]) : super(p.x, p.y);
  Circle.copy(Circle c) : this(c.x, c.y, c.r);
  double getR() => r;
  void setR(double r) { this.r = r; }
  @override
  void printIt() => print('<Circle x: ${x.toStringAsFixed(6)} y: ${y.toStringAsFixed(6)} radius: ${r.toStringAsFixed(6)}>');
}

void main() {
  final List<Point> list = [
    Point(), Point(3, 4), Point(0, 4), Point(3),
    Circle(), Circle(3, 4), Circle(3, 4, 7), Circle(0, 0, 10), Circle(127),
  ];
  for (final q in list) {
    q.printIt();
  }
  final p = Point(1.25, 3.87);
  p.printIt();
  p.setX(10.81);
  p.printIt();
  final Point c = Circle.fromPoint(p, 21.4);
  c.printIt();
  c.setX(1.0);
  c.printIt();
}
