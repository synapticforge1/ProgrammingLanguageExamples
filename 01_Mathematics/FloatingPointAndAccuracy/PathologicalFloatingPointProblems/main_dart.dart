// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Transliterated from main_cs.cs (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).
const String e = '2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351';

BigInt pow10(int n) => BigInt.from(10).pow(n);

// num / den with 16 decimals, half up
String ratio16(BigInt num, BigInt den) {
  final neg = num.sign * den.sign < 0;
  final d = den.abs();
  final q = (num.abs() * pow10(16) * BigInt.two + d) ~/ (d * BigInt.two);
  final t = q.toString().padLeft(17, '0');
  return (neg && q != BigInt.zero ? '-' : '') +
      t.substring(0, t.length - 16) +
      '.' +
      t.substring(t.length - 16);
}

void wrongConvergence() {
  // v(n) = N(n) / N(n-1) with N(k+1) = 111 N(k) - 1130 N(k-1) + 3000 N(k-2): the same sequence, in exact integers
  final nn = List<BigInt>.filled(101, BigInt.zero);
  nn[0] = BigInt.one;
  nn[1] = BigInt.two;
  nn[2] = BigInt.from(-8);
  for (var k = 3; k <= 100; k++) {
    nn[k] = BigInt.from(111) * nn[k - 1] -
        BigInt.from(1130) * nn[k - 2] +
        BigInt.from(3000) * nn[k - 3];
  }
  for (final n in [3, 4, 5, 6, 7, 8, 20, 30, 50, 100]) {
    print('${n.toString().padLeft(4)} -> ${ratio16(nn[n], nn[n - 1])}');
  }
  print('');
}

// value = m / 10^s, rounded to 500 significant digits, half to even
(BigInt, int) round500(BigInt m, int s) {
  while (true) {
    final mag = m.abs();
    final d = mag.toString().length;
    if (d <= 500) return (m, s);
    final k = d - 500;
    final p = pow10(k);
    var q = mag ~/ p;
    final r = mag - q * p;
    final c = (r * BigInt.two).compareTo(p);
    if (c > 0 || (c == 0 && q.isOdd)) q += BigInt.one;
    m = m.sign < 0 ? -q : q;
    s -= k;
  }
}

String balance(int years) {
  final digits = e.replaceAll('.', '');
  final s0 = digits.length - 1;
  var (m, s) = round500(BigInt.parse(digits) - pow10(s0), s0);
  for (var year = 1; year <= years; year++) {
    (m, s) = round500(m * BigInt.from(year), s);
    (m, s) = round500(m - pow10(s), s);
  }
  return ratio16(m, pow10(s));
}

void chaoticBankSociety() {
  print('Bank balance after 25 years =  ${balance(25)}');
  print('');
  for (var year = 200; year <= 255; year += 5) {
    print('$year -> ${balance(year)}');
  }
  print('');
}

void siegfriedRump() {
  final a = BigInt.from(77617);
  final b = BigInt.from(33096);
  final a2 = a * a, b2 = b * b, b4 = b2 * b2, b6 = b4 * b2, b8 = b4 * b4;
  // 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4
  final clause1 = b6 * BigInt.from(1335) ~/ BigInt.from(4);
  final clause2 = a2 *
      (BigInt.from(11) * a2 * b2 - b6 - BigInt.from(121) * b4 - BigInt.two);
  final clause3 = b8 * BigInt.from(11) ~/ BigInt.two;
  final twoB = b * BigInt.two;
  // the three integer clauses plus a / (2b), over the denominator 2b
  final num = (clause1 + clause2 + clause3) * twoB + a;
  print('rump(77617, 33096) =  ${ratio16(num, twoB)}');
}

void main() {
  wrongConvergence();
  chaoticBankSociety();
  siegfriedRump();
}
