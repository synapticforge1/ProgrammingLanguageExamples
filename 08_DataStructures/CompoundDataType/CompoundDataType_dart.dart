class Point<T> {
  T x;
  T y;

  Point(this.x, this.y);
}

void main() {
  var p = Point<double>(1.0, 2.5); // p is of type Point<double>
  print('x=${p.x}, y=${p.y}');
}
