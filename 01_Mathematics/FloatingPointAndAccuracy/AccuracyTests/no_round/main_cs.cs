// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
using System;
using System.Globalization;

// Note (.NET): WriteLine follows the system's language and would print 0,1111111111111111 on a German system; the
// invariant culture always writes a point.
CultureInfo.CurrentCulture = CultureInfo.InvariantCulture;

Show(1, 18);
Show(56998, 57006);

static void Show(int first, int last)
{
    for (int n = first; n <= last; n++)
    {
        Console.WriteLine(n / 9.0);
    }
}
