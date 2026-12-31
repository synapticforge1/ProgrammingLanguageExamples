// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
List<double> centroid(List<List<double>> pts) {
  final n = pts.length;
  final d = pts[0].length;
  final ctr = List<double>.filled(d, 0.0);
  for (var j = 0; j < d; j++) {
    for (var i = 0; i < n; i++) {
      ctr[j] += pts[i][j];
    }
    ctr[j] /= n;
  }
  return ctr;
}

// Dart's double.toString is the shortest round-trip form with ".0" on a whole number, like Python's repr
String braces(List<double> v) => '{${v.join(', ')}}';

void main() {
  final sets = <List<List<double>>>[
    [[1.0], [2.0], [3.0]],
    [[8.0, 2.0], [0.0, 0.0]],
    [[5.0, 5.0, 0.0], [10.0, 10.0, 0.0]],
    [[1.0, 3.1, 6.5], [-2.0, -5.0, 3.4], [-7.0, -4.0, 9.0], [2.0, 0.0, 3.0]],
    [[0.0, 0.0, 0.0, 0.0, 1.0], [0.0, 0.0, 0.0, 1.0, 0.0], [0.0, 0.0, 1.0, 0.0, 0.0], [0.0, 1.0, 0.0, 0.0, 0.0]],
  ];
  for (final pts in sets) {
    print('{${pts.map(braces).join(', ')}} => Centroid: ${braces(centroid(pts))}');
  }
}
