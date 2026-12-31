// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
// Note (C): printf has no default float format. %g, the general one, shows 6 significant digits; %.17g shows every digit.
#include <stdio.h>

static void show(int first, int last) {
    for (int n = first; n <= last; n++) {
        double x = n / 9.0;
        printf("%g\n", x);
    }
}

int main(void) {
    show(1, 18);
    show(56998, 57006);
    return 0;
}
