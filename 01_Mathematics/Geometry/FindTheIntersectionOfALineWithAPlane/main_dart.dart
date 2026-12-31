// Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

double dot(List<double> a, List<double> b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];

List<double> linePlaneCollision(List<double> planeNormal, List<double> planePoint, List<double> rayDirection, List<double> rayPoint,
    {double epsilon = 1e-6}) {
  final ndotu = dot(planeNormal, rayDirection);
  if (ndotu.abs() < epsilon) {
    throw StateError('no intersection or line is within plane');
  }

  final w = [for (var i = 0; i < 3; i++) rayPoint[i] - planePoint[i]];
  final si = -dot(planeNormal, w) / ndotu;
  return [for (var i = 0; i < 3; i++) w[i] + si * rayDirection[i] + planePoint[i]];
}

// double.toString is the shortest form with ".0" on a whole number, like Python's repr; -0.0 is shown as 0.0
String fmt(double x) => (x == 0 ? 0.0 : x).toString();

void main() {
  // Define plane
  final planeNormal = [0.0, 0.0, 1.0];
  final planePoint = [0.0, 0.0, 5.0]; // Any point on the plane

  // Define ray
  final rayDirection = [0.0, -1.0, -1.0];
  final rayPoint = [0.0, 0.0, 10.0]; // Any point along the ray

  final psi = linePlaneCollision(planeNormal, planePoint, rayDirection, rayPoint);
  print('intersection at [${psi.map(fmt).join(', ')}]');
}
