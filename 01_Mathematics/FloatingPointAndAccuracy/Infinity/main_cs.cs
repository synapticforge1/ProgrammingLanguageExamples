// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;

class Program
{
    static double PositiveInfinity()
    {
        return double.PositiveInfinity;
    }

    static string TF(bool b) { return b ? "true" : "false"; }

    static void Show(double x)
    {
        Console.WriteLine(TF(double.IsInfinity(x)));
        Console.WriteLine(TF(double.IsFinite(x)));
        Console.WriteLine(TF(x < 0) + " " + TF(x > 0));
    }

    static void Main()
    {
        Show(PositiveInfinity());
        Show(-PositiveInfinity());
    }
}
