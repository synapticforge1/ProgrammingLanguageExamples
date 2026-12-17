// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int? fib(int n) {
  int actualFib(int n) {
    if (n < 2) {
      return n;
    } else {
      return actualFib(n - 1) + actualFib(n - 2);
    }
  }

  if (n < 0) {
    return null;
  } else {
    return actualFib(n);
  }
}

void main() {
  for (final n in [-1, 0, 1, 2, 3, 4, 5, 10]) {
    print('Fib($n) = ${fib(n) ?? "None"}');
  }
}
