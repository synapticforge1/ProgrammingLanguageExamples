// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Written for this collection from the task description (Rosetta Code has no Dart solution; the Python version's algorithm, one isolate per number). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:isolate';
import 'dart:math';

const numbers = [
  112272537195293,
  112582718962171,
  112272537095293,
  115280098190773,
  115797840077099,
  1099726829285419,
];

int lowestFactor(int n, [int start = 3]) {
  if (n % 2 == 0) return 2;
  final searchMax = sqrt(n).floor() + 1;
  for (var i = start; i < searchMax; i += 2) {
    if (n % i == 0) return i;
  }
  return n;
}

List<int> primeFactors(int n, int lowest) {
  final pf = <int>[];
  while (n > 1) {
    pf.add(lowest);
    n ~/= lowest;
    lowest = lowestFactor(n, max(lowest, 3));
  }
  return pf;
}

Future<void> main() async {
  // One isolate per number; Future.wait returns the results in input order.
  final lowest = await Future.wait(
    numbers.map((n) => Isolate.run(() => lowestFactor(n))),
  );

  print('For these numbers:');
  numbers.forEach(print);

  var best = 0;
  for (var i = 1; i < numbers.length; i++) {
    if (lowest[i] > lowest[best] ||
        (lowest[i] == lowest[best] && numbers[i] > numbers[best])) {
      best = i;
    }
  }
  print('The one with the largest minimum prime factor is ${numbers[best]}:');
  print('All its prime factors in order are: ${primeFactors(numbers[best], lowest[best])}');
}
