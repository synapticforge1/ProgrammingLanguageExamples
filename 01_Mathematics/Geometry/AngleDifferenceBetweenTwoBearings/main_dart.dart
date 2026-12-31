// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
double deltaBearing(double b1, double b2) {
  // Dart's % is never negative, so remainder() (the fmod) is used
  final r = (b2 - b1).remainder(360.0);
  if (r < -180.0) return r + 360.0;
  if (r >= 180.0) return r - 360.0;
  return r;
}

String fmt(double x) => x.toStringAsFixed(11).padLeft(19);

void main() {
  final data = <List<double>>[
    [20, 45],
    [-45, 45],
    [-85, 90],
    [-95, 90],
    [-45, 125],
    [-45, 145],
    [29.4803, -88.6381],
    [-78.3251, -159.036],
    [-70099.74233810938, 29840.67437876723],
    [-165313.6666297357, 33693.9894517456],
    [1174.8380510598456, -154146.66490124757],
    [60175.77306795546, 42213.07192354373],
  ];
  print('.-------- b1 --------.-------- b2 --------.-------- db --------.');
  for (final d in data) {
    print('| ${fmt(d[0])}| ${fmt(d[1])}| ${fmt(deltaBearing(d[0], d[1]))}|');
  }
}
