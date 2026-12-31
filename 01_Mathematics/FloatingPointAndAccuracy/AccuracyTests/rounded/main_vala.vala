// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// Math.round() sends a half away from zero: 2.5 gives 3, -2.5 gives -3.
// Note (Vala 0.56): a double becomes text with 17 significant digits (%.17g), so the 10 digits kept here are followed by
// the difference between the stored number and the decimal one: 0.1111111111 prints as 0.11111111110000001.
double sciround (double value, int sigfigs) {
    if (value == 0) return 0;
    int sign = value < 0 ? -1 : 1;
    double abs_value = Math.fabs (value);
    int exponent = (int) Math.floor (Math.log10 (abs_value) + 1);
    int64 sigfigp1 = (int64) Math.trunc (abs_value * Math.pow (10, sigfigs - exponent + 1)) -
                     (int64) Math.trunc (abs_value * Math.pow (10, sigfigs - exponent)) * 10;
    int64 sigfig = (int64) Math.trunc (abs_value * Math.pow (10, sigfigs - exponent)) -
                   (int64) Math.trunc (abs_value * Math.pow (10, sigfigs - exponent - 1)) * 10;
    double wholenumber = sigfigp1 == 5 && sigfig % 2 == 0
        ? Math.floor (abs_value * Math.pow (10, sigfigs - exponent))
        : Math.round (abs_value * Math.pow (10, sigfigs - exponent));
    return sign * wholenumber / Math.pow (10, sigfigs - exponent);
}

void main () {
    const int DIGT = 10;
    int[] numerators = {
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
        56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006
    };
    foreach (int num in numerators) {
        print (@"$(sciround (num / 9.0, DIGT))\n");
        if (num <= 18) print (@"$(sciround (num / 7.0, DIGT))\n");
    }
}
