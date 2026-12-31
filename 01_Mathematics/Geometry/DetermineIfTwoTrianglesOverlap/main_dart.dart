// Rosetta Code: Determine if two triangles overlap - https://rosettacode.org/wiki/Determine_if_two_triangles_overlap
// Transliterated from main_py.py (Rosetta Code has no Dart solution), with the determinant written out as the 2D formula of the RC C solution (the same value as numpy's 3x3 one for these inputs). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A triangle is six numbers: x1, y1, x2, y2, x3, y3. The eight cases are those of main_py.py; each prints the result, then the expected result.

double det2D(List<double> t) =>
    t[0] * (t[3] - t[5]) + t[2] * (t[5] - t[1]) + t[4] * (t[1] - t[3]);

// Triangles must be expressed anti-clockwise: swap the 2nd and 3rd points when allowed, else fail
bool checkTriWinding(List<double> t, bool allowReversed) {
  if (det2D(t) < 0.0) {
    if (!allowReversed) return false;
    final x = t[2], y = t[3];
    t[2] = t[4];
    t[3] = t[5];
    t[4] = x;
    t[5] = y;
  }
  return true;
}

bool triTri2D(List<double> t1, List<double> t2, {double eps = 0.0, bool allowReversed = false, bool onBoundary = true}) {
  if (!checkTriWinding(t1, allowReversed) || !checkTriWinding(t2, allowReversed)) return false;

  // Points on the boundary are considered as colliding when onBoundary, else they are not
  bool chkEdge(List<double> t) => onBoundary ? det2D(t) < eps : det2D(t) <= eps;

  // For each edge E of one triangle, if all points of the other lie on the external side of E the triangles do not collide.
  for (final pair in [[t1, t2], [t2, t1]]) {
    final a = pair[0], b = pair[1];
    for (var i = 0; i < 3; i++) {
      final j = (i + 1) % 3;
      var all = true;
      for (var k = 0; k < 3; k++) {
        if (!chkEdge([a[2 * i], a[2 * i + 1], a[2 * j], a[2 * j + 1], b[2 * k], b[2 * k + 1]])) all = false;
      }
      if (all) return false;
    }
  }
  return true;
}

void show(bool got, bool expected) => print('${got ? "True" : "False"} ${expected ? "True" : "False"}');

void main() {
  show(triTri2D([0, 0, 5, 0, 0, 5], [0, 0, 5, 0, 0, 6]), true);
  show(triTri2D([0, 0, 0, 5, 5, 0], [0, 0, 0, 6, 5, 0], allowReversed: true), true);
  show(triTri2D([0, 0, 5, 0, 0, 5], [-10, 0, -5, 0, -1, 6]), false);
  show(triTri2D([0, 0, 5, 0, 2.5, 5], [0, 4, 2.5, -1, 5, 4]), true);
  show(triTri2D([0, 0, 1, 1, 0, 2], [2, 1, 3, 0, 3, 2]), false);
  show(triTri2D([0, 0, 1, 1, 0, 2], [2, 1, 3, -2, 3, 4]), false);
  // Barely touching
  show(triTri2D([0, 0, 1, 0, 0, 1], [1, 0, 2, 0, 1, 1], onBoundary: true), true);
  show(triTri2D([0, 0, 1, 0, 0, 1], [1, 0, 2, 0, 1, 1], onBoundary: false), false);
}
