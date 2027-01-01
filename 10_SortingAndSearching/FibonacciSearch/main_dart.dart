// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
import 'dart:math';

int fibonacciSearch(List<int> lys, int val) {
  var fibMMinus2 = 0;
  var fibMMinus1 = 1;
  var fibM = fibMMinus1 + fibMMinus2;
  while (fibM < lys.length) {
    fibMMinus2 = fibMMinus1;
    fibMMinus1 = fibM;
    fibM = fibMMinus1 + fibMMinus2;
  }
  var index = -1;
  while (fibM > 1) {
    final i = min(index + fibMMinus2, lys.length - 1);
    if (lys[i] < val) {
      fibM = fibMMinus1;
      fibMMinus1 = fibMMinus2;
      fibMMinus2 = fibM - fibMMinus1;
      index = i;
    } else if (lys[i] > val) {
      fibM = fibMMinus2;
      fibMMinus1 = fibMMinus1 - fibMMinus2;
      fibMMinus2 = fibM - fibMMinus1;
    } else {
      return i;
    }
  }
  if (fibMMinus1 != 0 && index < lys.length - 1 && lys[index + 1] == val) {
    return index + 1;
  }
  return -1;
}

void show(List<int> lys, int val) {
  final index = fibonacciSearch(lys, val);
  print(index >= 0 ? '$val: index $index' : '$val: not in the list');
}

void main() {
  final numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];
  print(numbers);
  for (final val in [6, 1, 11, 0, 12]) {
    show(numbers, val);
  }

  final primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
  print(primes);
  for (final val in [2, 3, 13, 29, 31, 1, 12, 40]) {
    show(primes, val);
  }
}
