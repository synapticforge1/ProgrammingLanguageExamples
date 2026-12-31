// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
BigInt isqrt(BigInt x) {
  if (x < BigInt.zero) {
    throw ArgumentError('Argument cannot be negative');
  }
  var q = BigInt.one;
  while (q <= x) {
    q <<= 2;
  }
  var z = x;
  var r = BigInt.zero;
  while (q > BigInt.one) {
    q >>= 2;
    final t = z - r - q;
    r >>= 1;
    if (t >= BigInt.zero) {
      z = t;
      r += q;
    }
  }
  return r;
}

String commatize(BigInt n) {
  final s = n.toString();
  final o = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) {
      o.write(',');
    }
    o.write(s[i]);
  }
  return o.toString();
}

void main() {
  print('The integer square root of integers from 0 to 65 are:');
  final line = StringBuffer();
  for (var i = 0; i <= 65; i++) {
    line.write('${isqrt(BigInt.from(i))} ');
  }
  print(line.toString());

  print('\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:');
  print('power                                    7 ^ power                                                 integer square root');
  print('----- --------------------------------------------------------------------------------- -----------------------------------------');
  var pow7 = BigInt.from(7);
  final bi49 = BigInt.from(49);
  for (var i = 1; i <= 73; i += 2) {
    print('${i.toString().padLeft(2)} ${commatize(pow7).padLeft(84)}   ${commatize(isqrt(pow7)).padLeft(41)}');
    pow7 *= bi49;
  }
}
