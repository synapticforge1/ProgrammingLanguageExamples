// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
// Note (C3 0.8.7): printn shows a float with 6 decimals; io::printfn("%.17g", x) shows every digit.
module accuracy;
import std::io;

fn void show(int first, int last)
{
    for (int n = first; n <= last; n++)
    {
        double x = n / 9.0;
        io::printn(x);
    }
}

fn void main()
{
    show(1, 18);
    show(56998, 57006);
}
