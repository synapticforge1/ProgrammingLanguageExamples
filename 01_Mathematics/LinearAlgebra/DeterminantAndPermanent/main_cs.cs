// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data (the four matrices of main_py.py) and its output format (Fmt: a whole number gets ".0", as Python prints a float). See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq; // This is required for LINQ extension methods

class Program
{
    static IEnumerable<IEnumerable<int>> GetPermutations(IEnumerable<int> list, int length)
    {
        if (length == 1) return list.Select(t => new int[] { t });

        return GetPermutations(list, length - 1)
            .SelectMany(t => list.Where(e => !t.Contains(e)),
                        (t1, t2) => t1.Concat(new int[] { t2 }));
    }

    static double Determinant(double[][] m)
    {
        double d = 0;
        var p = new List<int>();
        for (int i = 0; i < m.Length; i++)
        {
            p.Add(i);
        }

        var permutations = GetPermutations(p, p.Count);
        foreach (var perm in permutations)
        {
            double pr = 1;
            int sign = Math.Sign(GetPermutationSign(perm.ToList()));
            for (int i = 0; i < perm.Count(); i++)
            {
                pr *= m[i][perm.ElementAt(i)];
            }
            d += sign * pr;
        }

        return d;
    }

    static int GetPermutationSign(IList<int> perm)
    {
        int inversions = 0;
        for (int i = 0; i < perm.Count; i++)
            for (int j = i + 1; j < perm.Count; j++)
                if (perm[i] > perm[j])
                    inversions++;
        return inversions % 2 == 0 ? 1 : -1;
    }

    static double Permanent(double[][] m)
    {
        double d = 0;
        var p = new List<int>();
        for (int i = 0; i < m.Length; i++)
        {
            p.Add(i);
        }

        var permutations = GetPermutations(p, p.Count);
        foreach (var perm in permutations)
        {
            double pr = 1;
            for (int i = 0; i < perm.Count(); i++)
            {
                pr *= m[i][perm.ElementAt(i)];
            }
            d += pr;
        }

        return d;
    }

    // whole numbers print with ".0", as Python prints a float
    static string Fmt(double x)
    {
        var s = x.ToString("R", System.Globalization.CultureInfo.InvariantCulture);
        return s.Contains('.') || s.Contains('E') ? s : s + ".0";
    }

    static void Main(string[] args)
    {
        double[][][] matrices = new double[][][] {
            new double[][] { new double[] { 1 } },
            new double[][] { new double[] { 1, 2 }, new double[] { 3, 4 } },
            new double[][] { new double[] { 2, 9, 4 }, new double[] { 7, 5, 3 }, new double[] { 6, 1, 8 } },
            new double[][] { new double[] { 1, 2, 3, 4 }, new double[] { 4, 5, 6, 7 }, new double[] { 7, 8, 9, 10 }, new double[] { 10, 11, 12, 13 } },
        };
        foreach (var m in matrices)
        {
            Console.WriteLine($"m{m.Length} -> ");
            Console.WriteLine($"  determinant = {Fmt(Determinant(m))}");
            Console.WriteLine($"  permanent   = {Fmt(Permanent(m))}\n");
        }
    }
}
