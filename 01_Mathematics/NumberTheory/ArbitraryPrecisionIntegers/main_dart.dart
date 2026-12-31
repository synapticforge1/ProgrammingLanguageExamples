// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared output (main_py.py's line); the RC page's closing brace is added. See ATTRIBUTION.md.
import 'dart:math' show pow;

int fallingPowers(int base) =>
    base == 1 ? 1 : (pow(base, fallingPowers(base - 1)) as int);

void main() {
  final exponent = fallingPowers(4),
      s = BigInt.from(5).pow(exponent).toString();
  print('5**4**3**2 = ${s.substring(0, 20)}...${s.substring(s.length - 20)} and has ${s.length} digits');
}
