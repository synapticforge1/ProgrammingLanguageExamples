// Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;

static void SortArray(int[] a)
{
    int b = 0, e = a.Length - 1;
    while (b <= e)
    {
        int nb = e, ne = b;
        for (int i = b; i < e; i++)
        {
            if (a[i] > a[i + 1])
            {
                (a[i], a[i + 1]) = (a[i + 1], a[i]);
                ne = i;
            }
        }
        e = ne;
        for (int i = e - 1; i >= b; i--)
        {
            if (a[i] > a[i + 1])
            {
                (a[i], a[i + 1]) = (a[i + 1], a[i]);
                nb = i;
            }
        }
        b = nb + 1;
    }
}

var a = new[] { 7, 6, 5, 9, 8, 4, 3, 1, 2, 0 };
Console.WriteLine(string.Join(" ", a));
SortArray(a);
Console.WriteLine(string.Join(" ", a));
