// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Deterministic LCG shared by every language version of this example.
int state = 12345;
int rnd() {
  state = (state * 1664525 + 1013904223) % 4294967296;
  return state >> 16;
}

bool isSorted(List<int> a) {
  for (var i = 1; i < a.length; i++) {
    if (a[i] < a[i - 1]) return false;
  }
  return true;
}

void shuffle(List<int> a) {
  for (var i = a.length - 1; i >= 1; i--) {
    final j = rnd() % (i + 1);
    final t = a[i];
    a[i] = a[j];
    a[j] = t;
  }
}

int bogosort(List<int> a) {
  var count = 0;
  while (!isSorted(a)) {
    shuffle(a);
    count++;
  }
  return count;
}

void main() {
  final a = [4, 2, 5, 1, 3, 2];
  print(a.join(' '));
  final count = bogosort(a);
  print(a.join(' '));
}
