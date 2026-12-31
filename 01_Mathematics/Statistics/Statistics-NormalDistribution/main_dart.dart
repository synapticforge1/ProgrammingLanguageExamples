// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: none in the standard library (Random in dart:math is uniform).
import 'dart:math';

int state = 1;

// the next uniform value, never 0
double uniform() {
  state = state * 48271 % 2147483647;
  return state / 2147483647;
}

List<double> normalValues(double mean, double stddev, int size) {
  final data = <double>[];
  while (data.length < size) {
    final r = stddev * sqrt(-2 * log(uniform()));
    final angle = 2 * pi * uniform();
    data.add(mean + r * cos(angle));
    data.add(mean + r * sin(angle));
  }
  return data.sublist(0, size);
}

void main() {
  const size = 100000;
  final data = normalValues(50, 4, size);

  final mn = data.reduce((a, b) => a + b) / size;
  final sd = sqrt(data.fold(0.0, (sum, x) => sum + (x - mn) * (x - mn)) / size);
  final minVal = data.reduce(min);
  final maxVal = data.reduce(max);
  print('Sample mean = ${mn.toStringAsFixed(9)}; Stddev = ${sd.toStringAsFixed(9)}; '
      'max = ${maxVal.toStringAsFixed(9)}; min = ${minVal.toStringAsFixed(9)} for $size values');

  // Histogram calculation
  const binCount = 50;
  final binWidth = (maxVal - minVal) / binCount;
  final bins = List.filled(binCount, 0);
  for (final value in data) {
    bins[min((value - minVal) ~/ binWidth, binCount - 1)]++; // the largest value lies on the last edge
  }

  print('Histogram data:');
  for (var index = 0; index < binCount; index++) {
    final binStart = minVal + index * binWidth;
    final binEnd = binStart + binWidth;
    print('Bin ${index + 1}: [${binStart.toStringAsFixed(2)}, ${binEnd.toStringAsFixed(2)}] Count: ${bins[index]}');
  }
}
