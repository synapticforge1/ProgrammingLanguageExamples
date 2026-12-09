// Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;

static void SortArray(int[] a)
{
    int lo = 0, hi = a.Length - 1;
    bool swapped = true;
    while (swapped)
    {
        swapped = false;
        for (int i = lo; i < hi; i++)
        {
            if (a[i] > a[i + 1])
            {
                (a[i], a[i + 1]) = (a[i + 1], a[i]);
                swapped = true;
            }
        }
        if (!swapped) break;
        swapped = false;
        hi--;
        for (int i = hi - 1; i >= lo; i--)
        {
            if (a[i] > a[i + 1])
            {
                (a[i], a[i + 1]) = (a[i + 1], a[i]);
                swapped = true;
            }
        }
        lo++;
    }
}

var a = new[] { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
Console.WriteLine(string.Join(" ", a));
SortArray(a);
Console.WriteLine(string.Join(" ", a));
