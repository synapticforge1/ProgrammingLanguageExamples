// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void beadSort(List<int> a) {
  final n = a.length;
  var mx = a[0];
  for (final v in a) {
    if (v > mx) mx = v;
  }
  final beads = List<int>.filled(n * mx, 0);
  for (var i = 0; i < n; i++) {
    for (var j = 0; j < a[i]; j++) {
      beads[i * mx + j] = 1;
    }
  }
  for (var j = 0; j < mx; j++) {
    var sum = 0;
    for (var i = 0; i < n; i++) {
      sum += beads[i * mx + j];
      beads[i * mx + j] = 0;
    }
    for (var i = n - sum; i < n; i++) {
      beads[i * mx + j] = 1;
    }
  }
  for (var i = 0; i < n; i++) {
    var j = 0;
    while (j < mx && beads[i * mx + j] == 1) {
      j++;
    }
    a[i] = j;
  }
}

void main() {
  final x = [5, 3, 1, 7, 4, 1, 1, 20];
  print(x.join(' '));
  beadSort(x);
  print(x.join(' '));
}
