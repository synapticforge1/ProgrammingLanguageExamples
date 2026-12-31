// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
// Note (Vala 0.56): a double becomes text with 17 significant digits (%.17g), more than are needed to read it back, so
// 2.0 / 9.0 prints as 0.22222222222222221.
void show (int first, int last) {
    for (int n = first; n <= last; n++) {
        double x = n / 9.0;
        print (@"$x\n");
    }
}

void main () {
    show (1, 18);
    show (56998, 57006);
}
