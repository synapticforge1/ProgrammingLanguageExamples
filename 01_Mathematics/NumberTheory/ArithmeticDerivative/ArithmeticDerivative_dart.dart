import 'dart:math';
import 'dart:io';

typedef u64 = int;

void primeFactors(u64 n, List<u64> factors) {
  if (n < 2) return;
  int count = 0;
  List<int> inc = [4, 2, 4, 2, 4, 6, 2, 6];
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
  for (u64 k = 7, i = 0; k * k <= n;) {
    if (n % k == 0) {
      factors.add(k);
      n ~/= k;
    } else {
      k += inc[i];
      i = (i + 1) % 8;
    }
  }
  if (n > 1) {
    factors.add(n);
  }
}

double D(double n) {
  if (n < 0) return -D(-n);
  if (n < 2) return 0;
  List<u64> f = [];
  u64 g;
  if (n < 1e19) {
    primeFactors(n.toInt(), f);
  } else {
    g = (n / 100).toInt();
    primeFactors(g, f);
    f.addAll([2, 2, 5, 5]);
  }
  if (f.length == 1) return 1;
  if (f.length == 2) return (f[0] + f[1]).toDouble();
  double d = n / f[0];
  return D(d) * f[0] + d;
}

void main() {
  List<u64> ad = List.filled(200, 0);
  double pow;
  for (int n = -99; n < 101; ++n) {
    ad[n + 99] = D(n.toDouble()).toInt();
  }
  for (int n = 0; n < 200; ++n) {
    stdout.write('${ad[n].toString().padLeft(4)} ');
    if ((n + 1) % 10 == 0) stdout.writeln();
  }
  stdout.writeln();
  pow = 1;
  for (int m = 1; m < 21; ++m) {
    pow *= 10;
    stdout.writeln('D(10^${m.toString().padLeft(2)}) / 7 = ${D(pow) ~/ 7}');
  }
}
