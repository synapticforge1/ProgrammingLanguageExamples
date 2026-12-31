// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
const m = 2147483647;
int state = 1;

int dice5() {
  state = state * 48271 % m;
  return 1 + state * 5 ~/ m;
}

void checkDist(int Function() gen, int nRepeats, [double tolerance = 0.5]) {
  final occurs = <int, int>{};
  for (var i = 0; i < nRepeats; i++) {
    final d = gen();
    occurs[d] = (occurs[d] ?? 0) + 1;
  }

  final expected = nRepeats ~/ occurs.length;
  final maxError = (expected * tolerance / 100.0).toInt();
  print('Repetitions = $nRepeats, Expected = $expected');
  print('Tolerance = $tolerance%, Max Error = $maxError\n');
  print('Integer   Occurrences   Error  Acceptable');
  var allAcceptable = true;
  for (final k in occurs.keys.toList()..sort()) {
    final v = occurs[k]!;
    final error = (v - expected).abs();
    final acceptable = error <= maxError ? 'Yes' : 'No';
    if (acceptable == 'No') allAcceptable = false;
    print('  $k        ${'$v'.padLeft(5)}      ${'$error'.padLeft(5)}     $acceptable');
  }

  print('\nAcceptable overall: ${allAcceptable ? 'Yes' : 'No'}');
}

void main() {
  checkDist(dice5, 1000000);
  print('');
  checkDist(dice5, 100000);
}
