// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;

class Program
{
    static int SumOfSquares(IEnumerable<int> list)
    {
        return list.Sum(x => x * x);
    }
    static void Main(string[] args)
    {
        Console.WriteLine(SumOfSquares(new int[] { 1, 2, 3, 4, 5 })); // 55
        Console.WriteLine(new int[] { 1, 2, 3, 4, 5 }.Select(x => x * x).Sum());
        Console.WriteLine(new int[] { 1, 2, 3, 4, 5 }.Aggregate(0, (s, x) => s + x * x));
        Console.WriteLine(SumOfSquares(new int[] { })); // 0
    }
}
