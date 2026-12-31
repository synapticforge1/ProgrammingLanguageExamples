// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// Note (.NET): Math.Round() sends a half to the even neighbour: 2.5 gives 2, not 3. Math.Round(x,
// MidpointRounding.AwayFromZero) gives 3.
using System;
using System.Globalization;

// Note (.NET): WriteLine follows the system's language and would print 0,1111111111 on a German system; the invariant
// culture always writes a point.
CultureInfo.CurrentCulture = CultureInfo.InvariantCulture;

const int digt = 10;
int[] numerators =
[
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
    56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006
];
foreach (int num in numerators)
{
    Console.WriteLine(SciRound(num / 9.0, digt));
    if (num <= 18)
    {
        Console.WriteLine(SciRound(num / 7.0, digt));
    }
}

static double SciRound(double value, int sigfigs)
{
    if (value == 0) return 0;
    int sign = value < 0 ? -1 : 1;
    double absValue = Math.Abs(value);
    int exponent = (int)Math.Floor(Math.Log10(absValue) + 1);
    long sigfigp1 = (long)Math.Truncate(absValue * Math.Pow(10, sigfigs - exponent + 1)) -
                    (long)Math.Truncate(absValue * Math.Pow(10, sigfigs - exponent)) * 10;
    long sigfig = (long)Math.Truncate(absValue * Math.Pow(10, sigfigs - exponent)) -
                  (long)Math.Truncate(absValue * Math.Pow(10, sigfigs - exponent - 1)) * 10;
    double wholenumber = sigfigp1 == 5 && sigfig % 2 == 0
        ? Math.Floor(absValue * Math.Pow(10, sigfigs - exponent))
        : Math.Round(absValue * Math.Pow(10, sigfigs - exponent));
    return sign * wholenumber / Math.Pow(10, sigfigs - exponent);
}
