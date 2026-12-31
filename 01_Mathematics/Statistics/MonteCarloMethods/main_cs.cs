// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
// A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
using System;
using System.Globalization;

class Program {
    const long M = 2147483647;
    static long state = 1;

    static long Coordinate() {
        state = state * 48271 % M;
        return 2 * state - M;
    }

    static double MonteCarloPi(int n) {
        int inside = 0;

        for (int i = 0; i < n; i++) {
            long x = Coordinate(), y = Coordinate();
            if (x * x + y * y < M * M) {
                inside++;
            }
        }

        return 4.0 * inside / n;
    }

    static void Main(string[] args) {
        foreach (int value in new[] { 1000, 1000000, 10000000 }) {
            // Note (C# and F#): number formats follow the system's language (3,14 on a German system); the invariant culture gives a point.
            Console.WriteLine(MonteCarloPi(value).ToString("F7", CultureInfo.InvariantCulture));
        }
    }
}
