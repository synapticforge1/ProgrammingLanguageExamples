// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
void show(int first, int last) {
  for (var n = first; n <= last; n++) {
    print(n / 9.0);
  }
}

void main() {
  show(1, 18);
  show(56998, 57006);
}
