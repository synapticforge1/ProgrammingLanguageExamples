// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and output format (the list of main_py.py, n = 1 to 5, each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Numerics;

class Program
{
    static IEnumerable<Complex> RootsOfUnity(int degree)
    {
        return Enumerable
            .Range(0, degree)
            .Select(element => Complex.FromPolarCoordinates(1, 2 * Math.PI * element / degree));
    }

    // 14 significant digits ("E13" rounds the exact value, ties to even), shortest form, ".0" on whole numbers
    static string Fmt(double x)
    {
        var s = double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture)
            .ToString("R", CultureInfo.InvariantCulture);
        return s.Contains('.') || s.Contains('E') ? s : s + ".0";
    }

    static void Main()
    {
        for (var degree = 1; degree <= 5; degree++)
        {
            var parts = new List<string>();
            foreach (var root in RootsOfUnity(degree))
            {
                var r = Math.Abs(root.Real) < 1e-6 ? 0.0 : root.Real;
                var i = Math.Abs(root.Imaginary) < 1e-6 ? 0.0 : root.Imaginary;
                if (parts.Count == 0) parts.Add("1");
                else if (i == 0.0) parts.Add(Fmt(r));
                else if (r == 0.0) parts.Add(Fmt(i) + "i");
                else parts.Add(Fmt(r) + " + " + Fmt(i) + "i");
            }
            Console.WriteLine("[" + string.Join(", ", parts) + "]");
        }
    }
}
