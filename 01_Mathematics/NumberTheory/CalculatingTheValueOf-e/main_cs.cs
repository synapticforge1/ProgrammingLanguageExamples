// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and output format (the computed e and Math.E, each rounded to 14 significant digits, D74). See ATTRIBUTION.md.
using System;
using System.Globalization;

namespace CalculateE {
    class Program {
        public const double EPSILON = 1.0e-15;

        // 14 significant digits ("E13" rounds the exact value, ties to even), shortest form
        static string Fmt(double x) {
            return double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture)
                .ToString("R", CultureInfo.InvariantCulture);
        }

        static void Main(string[] args) {
            ulong fact = 1;
            double e = 2.0;
            double e0;
            uint n = 2;
            do {
                e0 = e;
                fact *= n++;
                e += 1.0 / fact;
            } while (Math.Abs(e - e0) >= EPSILON);
            Console.WriteLine("Computed e = " + Fmt(e));
            Console.WriteLine("Real e = " + Fmt(Math.E));
        }
    }
}
