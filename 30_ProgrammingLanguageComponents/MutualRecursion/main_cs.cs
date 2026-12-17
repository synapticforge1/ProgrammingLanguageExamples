// Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Linq;

Console.WriteLine("[" + string.Join(", ", Enumerable.Range(0, 20).Select(Hofstadter.F)) + "]");
Console.WriteLine("[" + string.Join(", ", Enumerable.Range(0, 20).Select(Hofstadter.M)) + "]");

class Hofstadter {
    static public int F(int n) {
        int result = 1;
        if (n > 0) {
            result = n - M(F(n-1));
        }

        return result;
    }

    static public int M(int n) {
        int result = 0;
        if (n > 0) {
            result = n - F(M(n - 1));
        }

        return result;
    }
}
