// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.

int interpolationSearch(List<int> a, int val) {
  var low = 0;
  var high = a.length - 1;
  while (low <= high && val >= a[low] && val <= a[high]) {
    if (a[low] == a[high]) {
      return low; // val lies between two equal numbers, so it is that number
    }
    // In Dart, / on two ints gives a double.
    final index = low + ((high - low) / (a[high] - a[low]) * (val - a[low])).truncate();
    if (a[index] == val) return index;
    if (a[index] < val) {
      low = index + 1;
    } else {
      high = index - 1;
    }
  }
  return -1;
}

void show(List<int> a, int val) {
  final index = interpolationSearch(a, val);
  print(index >= 0 ? '$val: index $index' : '$val: not in the list');
}

void main() {
  const numbers = [1, 2, 3, 4, 5, 6, 7, 8];
  print(numbers);
  for (final val in [6, 1, 8, 0, 9]) {
    show(numbers, val);
  }

  const primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
  print(primes);
  for (final val in [2, 3, 13, 29, 31, 1, 12, 40]) {
    show(primes, val);
  }

  const single = [4];
  print(single);
  show(single, 4);
}
