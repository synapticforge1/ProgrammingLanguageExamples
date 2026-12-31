// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

public class Test
{
    const long M = 2147483647;
    static long state = 1;

    static int Dice5()
    {
        state = state * 48271 % M;
        return (int)(state * 5 / M) + 1;
    }

    static void DistCheck(Func<int> func, int nRepeats, double delta)
    {
        var counts = new Dictionary<int, int>();

        for (int i = 0; i < nRepeats; i++)
        {
            int result = func();
            if (counts.ContainsKey(result))
                counts[result]++;
            else
                counts[result] = 1;
        }

        int target = nRepeats / counts.Count;
        int deltaCount = (int)(delta / 100.0 * target);
        Console.WriteLine("Repetitions = {0}, Expected = {1}", nRepeats, target);
        // Note (C# and F#): number formats follow the system's language (0,5 on a German system); the invariant culture gives a point.
        Console.WriteLine(string.Format(CultureInfo.InvariantCulture, "Tolerance = {0}%, Max Error = {1}\n", delta, deltaCount));
        Console.WriteLine("Integer   Occurrences   Error  Acceptable");

        bool allAcceptable = true;
        foreach (var key in counts.Keys.OrderBy(k => k))
        {
            int error = Math.Abs(target - counts[key]);
            bool acceptable = error <= deltaCount;
            if (!acceptable)
                allAcceptable = false;
            Console.WriteLine("  {0}        {1,5}      {2,5}     {3}", key, counts[key], error, acceptable ? "Yes" : "No");
        }
        Console.WriteLine("\nAcceptable overall: {0}", allAcceptable ? "Yes" : "No");
    }

    public static void Main(string[] args)
    {
        DistCheck(Dice5, 1_000_000, 0.5);
        Console.WriteLine();
        DistCheck(Dice5, 100_000, 0.5);
    }
}
