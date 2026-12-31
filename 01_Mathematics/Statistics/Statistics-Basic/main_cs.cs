// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data: plain loops replace the Math.NET package, whose histogram starts at the smallest number and whose deviation divides by n - 1. See ATTRIBUTION.md.
// Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
using System;
using System.Globalization;
using System.Linq;

class Program
{
    static long state = 1;

    static double NextDouble()
    {
        state = state * 48271 % 2147483647;
        return state / 2147483647.0;
    }

    static (double, double) Sd1(double[] X)
    {
        double mean = X.Sum() / X.Length;
        double sd = Math.Sqrt(X.Sum(x => (x - mean) * (x - mean)) / X.Length);
        return (sd, mean);
    }

    static (double, double) Sd2(double[] X)
    {
        double sx = 0, sxx = 0;
        int n = 0;
        foreach (double x in X)
        {
            sx += x;
            sxx += x * x;
            n++;
        }
        return (Math.Sqrt(n * sxx - sx * sx) / n, sx / n);
    }

    static void Run(int sampleSize)
    {
        double[] X = new double[sampleSize];
        for (int i = 0; i < sampleSize; i++)
            X[i] = NextDouble();

        Console.WriteLine("\n##\n## {0} numbers\n##", sampleSize);
        var (sd, mean) = Sd1(X);
        Console.WriteLine("  Naive  method: sd: {0:0.000000}, mean: {1:0.000000}", sd, mean);
        (sd, mean) = Sd2(X);
        Console.WriteLine("  Second method: sd: {0:0.000000}, mean: {1:0.000000}", sd, mean);
        Console.WriteLine();

        const int numBuckets = 10;
        var histogram = new int[numBuckets];
        foreach (double x in X)
            histogram[(int)(x * numBuckets)]++;
        int max = histogram.Max();
        for (int i = 0; i < numBuckets; i++)
        {
            string bar = new String('+', histogram[i] * 50 / max);
            Console.WriteLine("{0:0.0}: {1}", i / (double)numBuckets, bar);
        }
        Console.WriteLine();
    }

    static void Main(string[] args)
    {
        // Note (.NET): number formats follow the system's language (0,500 on a German one), so the invariant culture fixes the decimal point.
        CultureInfo.CurrentCulture = CultureInfo.InvariantCulture;
        for (int sampleSize = 10; sampleSize <= 100000; sampleSize *= 10)
            Run(sampleSize);
    }
}
