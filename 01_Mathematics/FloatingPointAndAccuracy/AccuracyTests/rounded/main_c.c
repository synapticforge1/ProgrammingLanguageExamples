// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// round() sends a half away from zero: 2.5 gives 3, -2.5 gives -3.
// Note (C): printf has no default float format. %g, the general one, shows 6 significant digits, so the 10 digits kept
// here do not all show; %.17g shows every digit.
#include <math.h>
#include <stdio.h>

static double sciround(double value, int sigfigs) {
    if (value == 0) return 0;
    int sign = value < 0 ? -1 : 1;
    double abs_value = fabs(value);
    int exponent = (int)floor(log10(abs_value) + 1);
    long long sigfigp1 = (long long)trunc(abs_value * pow(10, sigfigs - exponent + 1)) -
                         (long long)trunc(abs_value * pow(10, sigfigs - exponent)) * 10;
    long long sigfig = (long long)trunc(abs_value * pow(10, sigfigs - exponent)) -
                       (long long)trunc(abs_value * pow(10, sigfigs - exponent - 1)) * 10;
    double wholenumber = sigfigp1 == 5 && sigfig % 2 == 0
        ? floor(abs_value * pow(10, sigfigs - exponent))
        : round(abs_value * pow(10, sigfigs - exponent));
    return sign * wholenumber / pow(10, sigfigs - exponent);
}

int main(void) {
    const int digt = 10;
    const int numerators[] = {
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
        56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006
    };
    for (size_t i = 0; i < sizeof numerators / sizeof numerators[0]; i++) {
        int num = numerators[i];
        printf("%g\n", sciround(num / 9.0, digt));
        if (num <= 18) printf("%g\n", sciround(num / 7.0, digt));
    }
    return 0;
}
