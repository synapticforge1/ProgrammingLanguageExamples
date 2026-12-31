// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// math::round() sends a half away from zero: 2.5 gives 3, -2.5 gives -3.
// Note (C3 0.8.7): printn shows a float with 6 decimals, so the 10 digits kept here do not all show for numbers below
// 1000; io::printfn("%.17g", x) shows every digit.
module accuracy;
import std::io;
import std::math;

fn double sciround(double value, int sigfigs)
{
    if (value == 0) return 0;
    int sign = value < 0 ? -1 : 1;
    double abs_value = math::abs(value);
    int exponent = (int)math::floor(math::log10(abs_value) + 1);
    long sigfigp1 = (long)math::trunc(abs_value * math::pow(10.0, sigfigs - exponent + 1))
        - (long)math::trunc(abs_value * math::pow(10.0, sigfigs - exponent)) * 10;
    long sigfig = (long)math::trunc(abs_value * math::pow(10.0, sigfigs - exponent))
        - (long)math::trunc(abs_value * math::pow(10.0, sigfigs - exponent - 1)) * 10;
    double wholenumber = sigfigp1 == 5 && sigfig % 2 == 0
        ? math::floor(abs_value * math::pow(10.0, sigfigs - exponent))
        : math::round(abs_value * math::pow(10.0, sigfigs - exponent));
    return sign * wholenumber / math::pow(10.0, sigfigs - exponent);
}

fn void main()
{
    int digt = 10;
    int[*] numerators = {
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
        56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006
    };
    foreach (num : numerators)
    {
        io::printn(sciround(num / 9.0, digt));
        if (num <= 18) io::printn(sciround(num / 7.0, digt));
    }
}
