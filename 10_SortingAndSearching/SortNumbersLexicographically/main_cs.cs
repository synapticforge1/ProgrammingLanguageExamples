// Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using static System.Console;
using static System.Linq.Enumerable;
using System.Collections.Generic;
using System.Linq;

public class Program
{
    public static void Main() {
        WriteLine("In lexicographical order:\n");
        foreach (int n in new [] { 0, 5, 13, 21, -22 }) WriteLine($"{n,3}: [{string.Join(", ", LexOrder(n))}]");
    }

    public static IEnumerable<int> LexOrder(int n) => (n < 1 ? Range(n, 2 - n) : Range(1, n)).OrderBy(i => i.ToString(), System.StringComparer.Ordinal);
}
