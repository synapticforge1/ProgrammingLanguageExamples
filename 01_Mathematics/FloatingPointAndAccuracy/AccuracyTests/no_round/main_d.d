// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
// Note (D): writeln shows 6 significant digits; writefln("%.17g", x) shows every digit.
import std.stdio;

void show(int first, int last) {
    foreach (n; first .. last + 1) {
        double x = n / 9.0;
        writeln(x);
    }
}

void main() {
    show(1, 18);
    show(56998, 57006);
}
