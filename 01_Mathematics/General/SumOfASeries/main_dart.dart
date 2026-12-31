// Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
main() {
  var list = new List<int>.generate(1000, (i) => i + 1);

  num sum = 0;

  (list.map((x) => 1.0 / (x * x))).forEach((num e) {
    sum += e;
  });
  print(sum.toStringAsFixed(14));
}
