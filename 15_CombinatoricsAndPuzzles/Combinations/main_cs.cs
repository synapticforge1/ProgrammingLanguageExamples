// Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;

static void Comb(int pool, int need, ulong chosen, int at)
{
    if (pool < need + at) return; // not enough bits left
    if (need == 0)
    {
        var parts = new List<int>();
        for (int i = 0; i < pool; i++)
            if ((chosen & (1UL << i)) != 0) parts.Add(i);
        Console.WriteLine(string.Join(" ", parts));
        return;
    }
    // if we choose the current item, "or" (|) the bit to mark it so.
    Comb(pool, need - 1, chosen | (1UL << at), at + 1);
    Comb(pool, need, chosen, at + 1); // or don't choose it, go to next
}

Comb(5, 3, 0, 0);
