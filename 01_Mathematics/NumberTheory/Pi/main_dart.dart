// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';
void main() {
  // Gibbons' unbounded spigot with arbitrary-precision integers (Dart's BigInt).
  var q = BigInt.one;
  var r = BigInt.zero;
  var t = BigInt.one;
  var k = BigInt.one;
  var n = BigInt.from(3);
  var l = BigInt.from(3);
  final sb = StringBuffer();
  var count = 0;
  while (count < 1000) {
    if (BigInt.from(4) * q + r - t < n * t) {
      sb.write(n);
      count++;
      if (count % 40 == 0) {
        sb.write('\n');
      }
      final nr = BigInt.from(10) * (r - n * t);
      n = (BigInt.from(10) * (BigInt.from(3) * q + r)) ~/ t - BigInt.from(10) * n;
      q *= BigInt.from(10);
      r = nr;
    } else {
      final nr = (BigInt.two * q + r) * l;
      final nn = (q * (BigInt.from(7) * k) + BigInt.two + (r * l)) ~/ (t * l);
      q *= k;
      t *= l;
      l += BigInt.two;
      k += BigInt.one;
      n = nn;
      r = nr;
    }
  }
  stdout.write(sb);
}
