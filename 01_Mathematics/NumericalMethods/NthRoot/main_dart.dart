// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Transliterated from main_py.py (the Rosetta Code Dart solution calls pow(x, 1 / n) instead of the root algorithm the task asks for). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
import 'dart:math' show pow;

/// Returns a curried function to calculate the nth root.
double Function(int) Function(int) nthRoot(int precision) => (n) => (x) {
      double a = x / n, b;
      final threshold = 1 / pow(10.0, precision);
      while (true) {
        // Newton's method: b = (1/n) * ((n-1)*a + x/(a**(n-1)))
        b = (1 / n) * ((n - 1) * a + x / pow(a, n - 1));
        if ((a - b).abs() < threshold) break;
        a = b;
      }
      return b;
    };

/// The exact value of x (1 <= x < 2^53) rounded to the given number of decimals, a tie going to the even digit.
// Note (Dart): toStringAsFixed throws a RangeError above 20 decimals, so the digits are worked out with 64-bit integers.
String fixed(double x, int places) {
  const one = 1 << 52; // the fraction of such a double is a whole number of 1/2^52
  int whole = x.truncate();
  int frac = ((x - whole) * one).toInt();
  final digits = <int>[];
  for (var i = 0; i < places; i++) {
    frac *= 10;
    digits.add(frac ~/ one);
    frac %= one;
  }
  final last = places > 0 ? digits.last : whole;
  if (frac > one ~/ 2 || (frac == one ~/ 2 && last.isOdd)) {
    var i = places - 1;
    while (i >= 0 && digits[i] == 9) {
      digits[i--] = 0;
    }
    i >= 0 ? digits[i]++ : whole++;
  }
  return places > 0 ? '$whole.${digits.join()}' : '$whole';
}

String rootName(int n) => const {1: 'identity', 2: 'square root', 3: 'cube root'}[n] ?? '${n}th root';

void printNthRootTable(String header, List<(int, int, int)> inputs) {
  print(header);
  print('-' * 50);
  for (final (precision, n, x) in inputs) {
    final desc = '${rootName(n)} of $x at precision $precision';
    print('${desc.padRight(40)} -> ${fixed(nthRoot(precision)(n)(x), precision)}');
  }
}

void main() {
  printNthRootTable('Nth Root:', [(10, 5, 34), (20, 10, 42), (30, 2, 5)]);
}
