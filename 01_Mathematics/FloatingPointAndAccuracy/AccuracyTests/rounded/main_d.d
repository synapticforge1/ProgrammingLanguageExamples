// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// round() sends a half away from zero: 2.5 gives 3, -2.5 gives -3.
// Note (D): writeln shows 6 significant digits, so the 10 digits kept here do not all show; writefln("%.17g", x) shows
// every digit. round() returns a real, which has more digits than a double on some systems, so it is stored in a double.
import std.math;
import std.stdio;

double sciround(double value, int sigfigs) {
    if (value == 0) return 0;
    const int sign = value < 0 ? -1 : 1;
    const double absValue = abs(value);
    const int exponent = cast(int) floor(log10(absValue) + 1);
    const long sigfigp1 = cast(long) trunc(absValue * pow(10.0, sigfigs - exponent + 1))
        - cast(long) trunc(absValue * pow(10.0, sigfigs - exponent)) * 10;
    const long sigfig = cast(long) trunc(absValue * pow(10.0, sigfigs - exponent))
        - cast(long) trunc(absValue * pow(10.0, sigfigs - exponent - 1)) * 10;
    const double wholenumber = sigfigp1 == 5 && sigfig % 2 == 0
        ? floor(absValue * pow(10.0, sigfigs - exponent))
        : round(absValue * pow(10.0, sigfigs - exponent));
    return sign * wholenumber / pow(10.0, sigfigs - exponent);
}

void main() {
    const digt = 10;
    const numerators = [
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
        56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006
    ];
    foreach (num; numerators) {
        writeln(sciround(num / 9.0, digt));
        if (num <= 18) writeln(sciround(num / 7.0, digt));
    }
}
