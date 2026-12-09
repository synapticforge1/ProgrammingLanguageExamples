// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import 'dart:io';

void main() async {
  Future<void> sleepsort(Iterable<int> input) => Future.wait(input.map(
      (i) => Future.delayed(Duration(milliseconds: i * 50), () => stdout.write('$i '))));

  final values = [3, 1, 4, 1, 5, 9, 2, 6];
  print(values.join(' '));
  await sleepsort(values);
  print('');
}
