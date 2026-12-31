// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Each value is printed with the "G14" format (D74): 14 significant digits.
using System;
using System.Globalization;

namespace RosettaCode {
    class Program {
        static string G14(double x) {
            return x.ToString("G14", CultureInfo.InvariantCulture);
        }

        static void Main(string[] args) {
            double rad = Math.PI / 4;
            double deg = 45.0;
            Console.WriteLine("Sine: {0} {1}", G14(Math.Sin(rad)), G14(Math.Sin(deg * Math.PI / 180)));
            Console.WriteLine("Cosine: {0} {1}", G14(Math.Cos(rad)), G14(Math.Cos(deg * Math.PI / 180)));
            Console.WriteLine("Tangent: {0} {1}", G14(Math.Tan(rad)), G14(Math.Tan(deg * Math.PI / 180)));
            double arcsine = Math.Asin(Math.Sin(rad));
            Console.WriteLine("Arcsine: {0} {1}", G14(arcsine), G14(arcsine * 180 / Math.PI));
            double arccosine = Math.Acos(Math.Cos(rad));
            Console.WriteLine("Arccosine: {0} {1}", G14(arccosine), G14(arccosine * 180 / Math.PI));
            double arctangent = Math.Atan(Math.Tan(rad));
            Console.WriteLine("Arctangent: {0} {1}", G14(arctangent), G14(arctangent * 180 / Math.PI));
        }
    }
}
