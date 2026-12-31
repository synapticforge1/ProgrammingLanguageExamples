// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Narcissistics {
  final int maxLen;
  final List<int> power = List.filled(10, 0);
  late final List<int> dsum;
  final List<int> count = List.filled(10, 0);
  int len = 0;
  final List<int> results = [];

  Narcissistics(this.maxLen) {
    dsum = List.filled(maxLen + 1, 0);
  }

  void checkPerm() {
    final out = List.filled(10, 0);
    final s = dsum[0].toString();
    for (final d in s.codeUnits) {
      final c = d - 48;
      out[c] += 1;
      if (out[c] > count[c]) return;
    }
    if (s.length == len) results.add(dsum[0]);
  }

  void narc2(int pos, int d) {
    if (pos == 0) {
      checkPerm();
      return;
    }
    while (true) {
      dsum[pos - 1] = dsum[pos] + power[d];
      count[d] += 1;
      narc2(pos - 1, d);
      count[d] -= 1;
      if (d == 0) break;
      d -= 1;
    }
  }

  void show(int n) {
    len = n;
    results.clear();
    for (var i = 0; i < power.length; i++) {
      var p = 1;
      for (var j = 0; j < n; j++) {
        p *= i;
      }
      power[i] = p;
    }
    dsum[n] = 0;
    narc2(n, 9);
    results.sort();
    final output = StringBuffer('length $n: ');
    for (final r in results) {
      output.write('$r ');
    }
    print(output.toString());
  }
}

void main() {
  final narc = Narcissistics(8);
  for (var i = 1; i <= narc.maxLen; i++) {
    narc.show(i);
  }
}
