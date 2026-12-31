// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for the .NET library alone (no MathNet.Numerics package). See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: none in .NET (System.Random is uniform); the MathNet.Numerics package has Normal.
using System.Globalization;
using System.Linq;

// Note (.NET): number formats follow the system's language (0,500 on a German one), so the invariant culture fixes the decimal point.
CultureInfo.CurrentCulture = CultureInfo.InvariantCulture;
Program.RunNormal(100000);

partial class Program
{
    static ulong state = 1;

    static double Uniform() // never 0
    {
        state = state * 48271 % 2147483647;
        return state / 2147483647.0;
    }

    static void Samples(double[] X, double mean, double stddev)
    {
        for (int i = 0; i < X.Length; i += 2)
        {
            double r = stddev * Math.Sqrt(-2.0 * Math.Log(Uniform()));
            double angle = 2.0 * Math.PI * Uniform();
            X[i] = mean + r * Math.Cos(angle);
            if (i + 1 < X.Length)
                X[i + 1] = mean + r * Math.Sin(angle);
        }
    }

    internal static void RunNormal(int sampleSize)
    {
        double[] X = new double[sampleSize];
        Samples(X, 50, 4);

        double mean = X.Average();
        double standardDeviation = Math.Sqrt(X.Select(x => (x - mean) * (x - mean)).Average());
        double min = X.Min(), max = X.Max();
        Console.WriteLine($"Sample mean = {mean:F9}; Stddev = {standardDeviation:F9}; max = {max:F9}; min = {min:F9} for {sampleSize} values");

        const int numBuckets = 50;
        double width = (max - min) / numBuckets;
        int[] histogram = new int[numBuckets];
        foreach (double x in X)
            histogram[Math.Min((int)((x - min) / width), numBuckets - 1)]++; // the largest value lies on the last edge
        Console.WriteLine("Histogram data:");
        for (int i = 0; i < numBuckets; i++)
        {
            double lowerBound = min + i * width;
            Console.WriteLine($"Bin {i + 1}: [{lowerBound:F2}, {lowerBound + width:F2}] Count: {histogram[i]}");
        }
    }
}
