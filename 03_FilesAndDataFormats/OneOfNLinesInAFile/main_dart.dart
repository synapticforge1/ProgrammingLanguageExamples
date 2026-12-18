// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Park-Miller "minstd" generator, the same in every language: state starts at 1.
int state = 1;

int randrange(int n) {
  if (n == 1) return 0;
  state = state * 48271 % 2147483647;
  return state % n;
}

int? oneOfN(Iterable<int> lines) {
  int? choice;
  var i = 0;
  for (final line in lines) {
    if (randrange(i + 1) == 0) {
      choice = line;
    }
    i++;
  }
  return choice;
}

List<int> oneOfNTest([int n = 10, int trials = 1000000]) {
  final bins = List<int>.filled(n, 0);
  if (n != 0) {
    for (var i = 0; i < trials; i++) {
      final result = oneOfN(List<int>.generate(n, (k) => k));
      if (result != null) {
        bins[result]++;
      }
    }
  }
  return bins;
}

void main() {
  print(oneOfNTest());
}
