// Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

List<int> primeFactors(int n) {
  final List<int> factors = [];
  if (n < 2) return factors;
  const List<int> inc = [4, 2, 4, 2, 4, 6, 2, 6];
  while (n % 2 == 0) {
    factors.add(2);
    n ~/= 2;
  }
  while (n % 3 == 0) {
    factors.add(3);
    n ~/= 3;
  }
  while (n % 5 == 0) {
    factors.add(5);
    n ~/= 5;
  }
  int k = 7, i = 0;
  while (k * k <= n) {
    if (n % k == 0) {
      factors.add(k);
      n ~/= k;
    } else {
      k += inc[i];
      i = (i + 1) % 8;
    }
  }
  if (n > 1) factors.add(n);
  return factors;
}

double D(double n) {
  if (n < 0) return -D(-n);
  if (n < 2) return 0;
  List<int> factors;
  if (n < 1e19) {
    factors = primeFactors(n.toInt());
  } else {
    final int g = (n / 100).toInt();
    factors = primeFactors(g);
    factors.addAll([2, 2, 5, 5]);
  }
  final int length = factors.length;
  if (length == 1) return 1;
  if (length == 2) return (factors[0] + factors[1]).toDouble();
  final double d = n / factors[0];
  return D(d) * factors[0] + d;
}

void main() {
  final List<int> ad = List.filled(200, 0);
  for (int n = -99; n <= 100; n++) {
    ad[n + 99] = D(n.toDouble()).toInt();
  }
  for (int n = 0; n < 200; n++) {
    stdout.write('${ad[n].toString().padLeft(4)} ');
    if ((n + 1) % 10 == 0) stdout.writeln();
  }
  stdout.writeln();
  double pow = 1;
  for (int m = 1; m <= 20; m++) {
    pow *= 10;
    stdout.writeln('D(10^${m.toString().padLeft(2)}) / 7 = ${(D(pow) / 7).toStringAsFixed(0)}');
  }
}
