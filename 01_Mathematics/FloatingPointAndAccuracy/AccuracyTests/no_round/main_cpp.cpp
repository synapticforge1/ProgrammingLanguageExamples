// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
// Note (C++): << shows 6 significant digits unless std::setprecision asks for more; std::println("{}", x) (C++23) shows
// as many digits as the number needs.
#include <iostream>

void show(int first, int last) {
    for (int n = first; n <= last; n++) {
        double x = n / 9.0;
        std::cout << x << '\n';
    }
}

int main() {
    show(1, 18);
    show(56998, 57006);
}
