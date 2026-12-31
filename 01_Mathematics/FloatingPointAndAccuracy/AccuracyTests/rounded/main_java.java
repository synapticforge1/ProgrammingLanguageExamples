// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// Note (Java): Math.round() sends a half up (2.5 gives 3, -2.5 gives -2) and returns a long; Math.rint() sends it to the
// even neighbour and returns a double.
public class Main {
    static double sciround(double value, int sigfigs) {
        if (value == 0) return 0;
        int sign = value < 0 ? -1 : 1;
        double absValue = Math.abs(value);
        int exponent = (int) Math.floor(Math.log10(absValue) + 1);
        // a cast to long cuts off the decimals
        long sigfigp1 = (long) (absValue * Math.pow(10, sigfigs - exponent + 1)) -
                        (long) (absValue * Math.pow(10, sigfigs - exponent)) * 10;
        long sigfig = (long) (absValue * Math.pow(10, sigfigs - exponent)) -
                      (long) (absValue * Math.pow(10, sigfigs - exponent - 1)) * 10;
        double wholenumber = sigfigp1 == 5 && sigfig % 2 == 0
            ? Math.floor(absValue * Math.pow(10, sigfigs - exponent))
            : Math.round(absValue * Math.pow(10, sigfigs - exponent));
        return sign * wholenumber / Math.pow(10, sigfigs - exponent);
    }

    public static void main(String[] args) {
        final int digt = 10;
        int[] numerators = {
            1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
            56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006
        };
        for (int num : numerators) {
            System.out.println(sciround(num / 9.0, digt));
            if (num <= 18) {
                System.out.println(sciround(num / 7.0, digt));
            }
        }
    }
}
