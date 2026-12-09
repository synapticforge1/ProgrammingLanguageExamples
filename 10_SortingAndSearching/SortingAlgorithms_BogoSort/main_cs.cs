// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;

// Deterministic LCG shared by every language version of this example.
ulong state = 12345UL;

int Rnd()
{
    state = (state * 1664525UL + 1013904223UL) % 4294967296UL;
    return (int)(state >> 16);
}

static bool IsSorted(int[] a)
{
    for (int i = 1; i < a.Length; i++)
        if (a[i] < a[i - 1]) return false;
    return true;
}

void Shuffle(int[] a)
{
    for (int i = a.Length - 1; i >= 1; i--)
    {
        int j = Rnd() % (i + 1);
        (a[i], a[j]) = (a[j], a[i]);
    }
}

int Bogosort(int[] a)
{
    int count = 0;
    while (!IsSorted(a))
    {
        Shuffle(a);
        count++;
    }
    return count;
}

var arr = new[] { 4, 2, 5, 1, 3, 2 };
Console.WriteLine(string.Join(" ", arr));
Bogosort(arr);
Console.WriteLine(string.Join(" ", arr));
