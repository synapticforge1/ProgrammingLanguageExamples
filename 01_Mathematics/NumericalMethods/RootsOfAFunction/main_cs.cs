// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The exact hit is tested before the sign change, as in main_py.py.
using System;
using System.Globalization;

class Program
{
    // The "e6" format would write a three-digit exponent (e-016), so the format is spelled out.
    static string Exp(double x) => x.ToString("0.000000e+00", CultureInfo.InvariantCulture);

    public static void Main(string[] args)
    {
        Func<double, double> f = x => { return x * x * x - 3 * x * x + 2 * x; };

        double step = 0.001; // Smaller step values produce more accurate and precise results
        double start = -1;
        double stop = 3;
        double value = f(start);
        int sign = (value > 0) ? 1 : 0;

        // Check for root at start
        if (value == 0)
            Console.WriteLine("Root found at {0}", Exp(start));

        for (var x = start + step; x <= stop; x += step)
        {
            value = f(x);

            if (value == 0)
                // We hit a root
                Console.WriteLine("Root found at {0}", Exp(x));
            else if (((value > 0) ? 1 : 0) != sign)
                // We passed a root
                Console.WriteLine("Root found near {0}", Exp(x));

            // Update our sign
            sign = (value > 0) ? 1 : 0;
        }
    }
}
