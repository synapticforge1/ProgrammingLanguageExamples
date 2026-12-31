// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
// A function that is given the whole series so far and works in two passes (first the average, then the squared differences).
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

namespace standardDeviation
{
    class Program
    {
        static void Main(string[] args)
        {
            List<double> nums = new List<double> { 2, 4, 4, 4, 5, 5, 7, 9 };
            for (int i = 1; i <= nums.Count; i++)            
                Console.WriteLine($"{(int)nums[i - 1]}, {Fmt(sdev(nums.GetRange(0, i)))}");
        }

        static double sdev(List<double> nums)
        {
            List<double> store = new List<double>();
            foreach (double n in nums)
                store.Add((n - nums.Average()) * (n - nums.Average()));           

            return Math.Sqrt(store.Sum() / store.Count);
        }

        // 14 significant digits (D74; "E13" has 13 after the point), read back for the shortest form, ".0" on a whole number.
        // The invariant culture keeps the decimal point on systems whose language uses a comma.
        static string Fmt(double x)
        {
            var s = double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture)
                .ToString("R", CultureInfo.InvariantCulture);
            return s.Contains('.') || s.Contains('E') ? s : s + ".0";
        }
    }
}
