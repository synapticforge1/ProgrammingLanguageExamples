// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;

class Program
{
    // Park-Miller "minstd" generator, the same in every language: state starts at 1.
    private static long state = 1;

    private static int randrange(int n)
    {
        state = state * 48271 % 2147483647;
        return (int)(state % n);
    }

    public static int one_of_n(int n)
    {
        int currentChoice = 1;
        for (int i = 2; i <= n; i++)
        {
            if (randrange(i) == 0)
                currentChoice = i;
        }
        return currentChoice;
    }

    static void Main(string[] args)
    {
        Dictionary<int, int> results = new Dictionary<int, int>();
        for (int i = 1; i < 11; i++)
            results.Add(i, 0);

        for (int i = 0; i < 1000000; i++)
        {
            int result = one_of_n(10);
            results[result] = results[result] + 1;
        }

        var parts = new List<string>();
        for (int i = 1; i < 11; i++)
            parts.Add(results[i].ToString());
        Console.WriteLine("[" + string.Join(", ", parts) + "]");
    }
}
