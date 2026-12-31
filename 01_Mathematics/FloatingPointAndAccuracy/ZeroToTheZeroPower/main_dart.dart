// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0. A float or int base
// uses pow from dart:math; a Decimal base throws on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
import 'dart:io';
import 'dart:math';

String decimalPow(double base, int exponent) {
  if (base == 0.0 && exponent == 0) throw StateError('InvalidOperation');
  return '0';
}

void main() {
  const label = ['0', '0.0', '0', '0', '-0.0', '-0.0'];
  const decimal = [false, false, true, false, false, true];
  const value = [0.0, 0.0, 0.0, 0.0, -0.0, -0.0];
  final out = StringBuffer();
  for (var i = 0; i < 6; i++) {
    for (var j = 0; j < 6; j++) {
      String ans;
      try {
        ans = decimal[i]
            ? decimalPow(value[i], value[j].toInt())
            : pow(value[i], value[j]).toStringAsFixed(1);
      } on StateError {
        ans = '<Exception raised>';
      }
      out.write('${label[i].padLeft(5)} ** ${label[j].padRight(5)} =   $ans\n');
    }
  }
  stdout.write(out);
}
