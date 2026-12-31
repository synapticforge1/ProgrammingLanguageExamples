// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A stateful class that takes one number at a time.
import 'dart:math';

class SD {
  double sum = 0.0;
  double sum2 = 0.0;
  double n = 0.0;

  double calculate(double x) {
    sum += x;
    sum2 += x * x;
    n += 1.0;
    return sqrt(sum2 / n - (sum * sum) / (n * n));
  }
}

// 14 significant digits (D74; the values here are never exact ties), shortest form: Dart prints 1.0 and 0.5 like Python
String fmt(double x) => double.parse(x.toStringAsPrecision(14)).toString();

void main() {
  final sd = SD();
  for (final value in [2, 4, 4, 4, 5, 5, 7, 9]) {
    final result = sd.calculate(value.toDouble());
    print('$value, ${fmt(result)}');
  }
}
