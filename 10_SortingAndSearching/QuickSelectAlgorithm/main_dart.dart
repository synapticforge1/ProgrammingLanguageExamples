// Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int partition(List<int> v, int left, int right, int pivotIndex) {
  final pivotValue = v[pivotIndex];
  var t = v[pivotIndex];
  v[pivotIndex] = v[right];
  v[right] = t;
  var store = left;
  for (var i = left; i < right; i++) {
    if (v[i] < pivotValue) {
      t = v[store];
      v[store] = v[i];
      v[i] = t;
      store++;
    }
  }
  t = v[right];
  v[right] = v[store];
  v[store] = t;
  return store;
}

// k-th smallest (0-based); the middle pivot keeps the run deterministic
int select(List<int> v, int k) {
  var left = 0, right = v.length - 1;
  while (true) {
    if (left == right) return v[left];
    final pn = partition(v, left, right, (left + right) ~/ 2);
    final dist = pn - left;
    if (dist == k) return v[pn];
    if (k < dist) {
      right = pn - 1;
    } else {
      k -= dist + 1;
      left = pn + 1;
    }
  }
}

void main() {
  final v = [9, 8, 7, 6, 5, 0, 1, 2, 3, 4];
  print('[${List.generate(10, (i) => select(List.of(v), i)).join(', ')}]');
}
