// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.
import 'dart:math';

int jumpSearch(List<int> a, int val) {
  final length = a.length;
  final jump = sqrt(length).truncate();
  var left = 0, right = 0;
  while (left < length && a[left] <= val) {
    right = min(length - 1, left + jump);
    if (a[left] <= val && a[right] >= val) break;
    left += jump;
  }
  if (left >= length || a[left] > val) return -1;
  right = min(length - 1, right);
  for (var i = left; i <= right && a[i] <= val; i++) {
    if (a[i] == val) return i;
  }
  return -1;
}

void show(List<int> a, int val) {
  final index = jumpSearch(a, val);
  print(index >= 0 ? '$val: index $index' : '$val: not in the list');
}

void main() {
  const numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9];
  print(numbers);
  for (final val in [5, 1, 9, 0, 10]) {
    show(numbers, val);
  }

  const primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
  print(primes);
  for (final val in [2, 3, 13, 29, 31, 1, 12, 40]) {
    show(primes, val);
  }
}
