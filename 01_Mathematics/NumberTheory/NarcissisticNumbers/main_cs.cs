// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py (the Rosetta Code C# solution scans every number and prints one list, not the per-length lines of the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);
var narc = new Narcissistics(8);
for (int i = 1; i <= narc.MaxLen; i++) narc.Show(i);

class Narcissistics
{
    public int MaxLen;
    long[] power = new long[10];
    long[] dsum;
    int[] count = new int[10];
    int len = 0;
    List<long> results = new List<long>();

    public Narcissistics(int maxLen)
    {
        MaxLen = maxLen;
        dsum = new long[maxLen + 1];
    }

    void CheckPerm()
    {
        var o = new int[10];
        string s = dsum[0].ToString();
        foreach (char d in s)
        {
            int c = d - '0';
            o[c] += 1;
            if (o[c] > count[c]) return;
        }
        if (s.Length == len) results.Add(dsum[0]);
    }

    void Narc2(int pos, int d)
    {
        if (pos == 0)
        {
            CheckPerm();
            return;
        }
        while (true)
        {
            dsum[pos - 1] = dsum[pos] + power[d];
            count[d] += 1;
            Narc2(pos - 1, d);
            count[d] -= 1;
            if (d == 0) break;
            d -= 1;
        }
    }

    public void Show(int n)
    {
        len = n;
        results.Clear();
        for (int i = 0; i < power.Length; i++)
        {
            long p = 1;
            for (int j = 0; j < n; j++) p *= i;
            power[i] = p;
        }
        dsum[n] = 0;
        Narc2(n, 9);
        results.Sort();
        var output = new StringBuilder("length " + n + ": ");
        foreach (var r in results) output.Append(r).Append(' ');
        Console.WriteLine(output.ToString());
    }
}
