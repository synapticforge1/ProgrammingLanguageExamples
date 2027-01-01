// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
import 'dart:math';

int binarySearch(List<int> lys, int val) {
  var first = 0;
  var last = lys.length - 1;
  var index = -1;
  while (first <= last && index == -1) {
    final mid = (first + last) ~/ 2;
    if (lys[mid] == val) {
      index = mid;
    } else if (val < lys[mid]) {
      last = mid - 1;
    } else {
      first = mid + 1;
    }
  }
  return index;
}

int exponentialSearch(List<int> lys, int val) {
  if (lys[0] == val) return 0;
  var index = 1;
  while (index < lys.length && lys[index] <= val) {
    index *= 2;
  }
  return binarySearch(lys.sublist(0, min(index, lys.length)), val);
}

void show(List<int> lys, int val) {
  final index = exponentialSearch(lys, val);
  print(index >= 0 ? '$val: index $index' : '$val: not in the list');
}

void main() {
  final numbers = [1, 2, 3, 4, 5, 6, 7, 8];
  print(numbers);
  for (final val in [3, 1, 8, 0, 9]) {
    show(numbers, val);
  }

  final primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
  print(primes);
  for (final val in [2, 3, 13, 29, 31, 1, 12, 40]) {
    show(primes, val);
  }
}
