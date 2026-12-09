// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;

static void SortArray(int[] a)
{
    int n = a.Length;
    int gap = n;
    bool swapped = true;
    while (gap > 1 || swapped)
    {
        gap = gap * 10 / 13;
        if (gap == 9 || gap == 10) gap = 11;
        if (gap < 1) gap = 1;
        swapped = false;
        for (int i = 0, j = gap; j < n; i++, j++)
        {
            if (a[i] > a[j])
            {
                (a[i], a[j]) = (a[j], a[i]);
                swapped = true;
            }
        }
    }
}

var a = new[] { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
Console.WriteLine(string.Join(" ", a));
SortArray(a);
Console.WriteLine(string.Join(" ", a));
