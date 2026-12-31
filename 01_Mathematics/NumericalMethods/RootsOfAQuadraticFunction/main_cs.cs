// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the Rosetta Code version: Math.Sign(0) is 0, which makes q zero when b = 0, so the sign is chosen with a
// comparison. Numbers print rounded to 14 significant digits (D74): the complex division changes the last digits.
using System;
using System.Globalization;
using System.Numerics;

class QuadraticRoots
{
    static Tuple<Complex, Complex> Solve(double a, double b, double c)
    {
        double d = b * b - 4 * a * c;
        // the sign of b avoids cancellation; non-real roots have none, and -1 puts the positive imaginary part first
        int sign = b < 0 || d < 0 ? -1 : 1;
        var q = -(b + sign * Complex.Sqrt(d)) / 2;
        return Tuple.Create(q / a, c / q);
    }

    // "E13" rounds to 14 significant digits; "R" is the shortest form, written like Python's repr
    static string Num(double x)
    {
        var s = double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture)
            .ToString("R", CultureInfo.InvariantCulture).Replace('E', 'e');
        return s.Contains('.') || s.Contains('e') ? s : s + ".0";
    }

    static string Num(Complex z)
    {
        if (z.Imaginary == 0) return Num(z.Real);
        if (z.Real == 0) return Num(z.Imaginary) + "i";
        return $"{Num(z.Real)} + {Num(z.Imaginary)}i";
    }

    static void Main()
    {
        double[][] equations =
        {
            new[] { 1.0, 22.0, -1323.0 },   // two distinct real roots
            new[] { 6.0, -23.0, 20.0 },     //   with a != 1.0
            new[] { 1.0, -1.0e9, 1.0 },     //   with one root near zero
            new[] { 1.0, 2.0, 1.0 },        // one real root (double root)
            new[] { 1.0, 0.0, 1.0 },        // two imaginary roots
            new[] { 1.0, 1.0, 1.0 }         // two complex roots
        };
        foreach (var e in equations)
        {
            var (x1, x2) = Solve(e[0], e[1], e[2]);
            Console.WriteLine($"Equation({Num(e[0])}, {Num(e[1])}, {Num(e[2])})");
            Console.WriteLine(x1 == x2 ? $"X1,2 = {Num(x1)}" : $"X1 = {Num(x1)}, X2 = {Num(x2)}");
        }
    }
}
