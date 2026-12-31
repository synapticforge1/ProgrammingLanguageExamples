// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Adapted from the Rosetta Code Dart solution (GFDL 1.3), updated for the command line (that solution runs in a web page) and the shared test data. See ATTRIBUTION.md.
// Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
// A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
const m = 2147483647;
int state = 1;

void main() {
  for (var throws in [1000, 1000000, 10000000]) {
    print(computePi(throws).toStringAsFixed(7));
  }
}

/// Estimates π from the given number of random points.
double computePi(int total) {
  var points = generateRandom().take(total);
  var inside = points.where((p) => p.isInsideUnitCircle);
  // Area of a circle is A = π⋅r², therefore π = A/r².
  // The square around the unit circle has the area 4, so the ratio
  // of the points inside the circle should approach π / 4.
  return 4 * inside.length / total;
}

int nextCoordinate() {
  state = state * 48271 % m;
  return 2 * state - m;
}

Iterable<Point> generateRandom() sync* {
  while (true) {
    yield Point(nextCoordinate(), nextCoordinate());
  }
}

/// A point in units of 1 / m.
class Point {
  final int x, y;
  const Point(this.x, this.y);
  bool get isInsideUnitCircle => x * x + y * y < m * m;
}
