// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;

static void SortArray(int[] a)
{
    int lo = a[0], hi = a[0];
    foreach (var v in a)
    {
        if (v < lo) lo = v;
        if (v > hi) hi = v;
    }
    var count = new int[hi - lo + 1];
    foreach (var v in a) count[v - lo]++;
    int z = 0;
    for (int v = lo; v <= hi; v++)
        for (int j = 0; j < count[v - lo]; j++) a[z++] = v;
}

var a = new[] { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
Console.WriteLine(string.Join(" ", a));
SortArray(a);
Console.WriteLine(string.Join(" ", a));
