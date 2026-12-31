// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
using System;
using System.Globalization;

Console.WriteLine("Nth Root:");
Console.WriteLine(new string('-', 50));
foreach (var (precision, n, x) in new[] { (10, 5, 34), (20, 10, 42), (30, 2, 5) })
{
    string desc = $"{RootName(n)} of {x} at precision {precision}";
    double result = NthRoot(x, n, 1 / Math.Pow(10, precision));
    Console.WriteLine($"{desc,-40} -> {result.ToString("F" + precision, CultureInfo.InvariantCulture)}");
}

static double NthRoot(double A, int n, double p)
{
    double _n = (double)n;
    double[] x = new double[2];
    x[0] = A;
    x[1] = A / _n;
    while (Math.Abs(x[0] - x[1]) > p)
    {
        x[1] = x[0];
        x[0] = (1 / _n) * (((_n - 1) * x[1]) + (A / Math.Pow(x[1], _n - 1)));
    }
    return x[0];
}

static string RootName(int n) => n switch
{
    1 => "identity",
    2 => "square root",
    3 => "cube root",
    _ => $"{n}th root"
};
