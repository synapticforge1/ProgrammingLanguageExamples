// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.

// ---- the library ----
List<int> hailstone(int n) {
  final seq = <int>[n];
  while (n > 1) {
    n = n.isOdd ? 3 * n + 1 : n ~/ 2;
    seq.add(n);
  }
  return seq;
}

// The library's own demo.
void libraryMain() {
  final h = hailstone(27);
  print('hailstone(27) has ${h.length} elements, starts with ${h.sublist(0, 4)} and ends with ${h.sublist(h.length - 4)}.');
  var maxLen = 0, maxN = 0;
  for (var i = 1; i < 100000; i++) {
    final len = hailstone(i).length;
    if (len > maxLen) {
      maxLen = len;
      maxN = i;
    }
  }
  print('Maximum length $maxLen was found for hailstone($maxN) for numbers <100,000');
}

// ---- the client ----
void main() {
  libraryMain();

  const upto = 100000;
  final freq = <int, int>{};
  for (var n = 1; n < upto; n++) {
    freq.update(hailstone(n).length, (c) => c + 1, ifAbsent: () => 1);
  }
  var bestLen = 0, best = 0;
  freq.forEach((len, count) {
    if (count > best) {
      best = count;
      bestLen = len;
    }
  });
  print('The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<$upto, is $bestLen. It occurs $best times.');
}
