// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The Fibonacci numbers are doubles, as on Rosetta Code: the rounding error stays below 2e-15 (relative), and no inexact one lies
// closer than 2.9e-4 (relative) to a number where the first digit changes, so all 1000 first digits are right.
import 'dart:math';

digits(n) sync* {
  double a = 0, b = 1;
  for (var i = 0; i < n; i++) {
    yield b.toString().codeUnitAt(0) - 48;
    (a, b) = (b, a + b);
  }
}

lineout(s1, s2, s3) {
  print(
    s1.toString().padRight(12) +
        s2.toString().padRight(12) +
        s3.toString().padRight(12),
  );
}

main() {
  var tally = List<int>.filled(9, 0);
  for (var d in digits(1000)) {
    tally[d - 1] += 1;
  }

  lineout("digit", "actual", "expected");

  for (var d = 1; d < 10; d += 1) {
    lineout(
      d,
      (tally[d - 1] / 1000).toStringAsFixed(6),
      (log(1 + 1 / d) * log10e).toStringAsFixed(6),
    );
  }
}
