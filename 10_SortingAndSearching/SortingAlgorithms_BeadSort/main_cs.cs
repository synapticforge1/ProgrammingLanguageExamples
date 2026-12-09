// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;

static void BeadSort(int[] a)
{
    int n = a.Length;
    int mx = 0;
    foreach (var v in a) if (v > mx) mx = v;
    var beads = new byte[n * mx];
    for (int i = 0; i < n; i++)
        for (int j = 0; j < a[i]; j++) beads[i * mx + j] = 1;
    for (int j = 0; j < mx; j++)
    {
        int sum = 0;
        for (int i = 0; i < n; i++)
        {
            sum += beads[i * mx + j];
            beads[i * mx + j] = 0;
        }
        for (int i = n - sum; i < n; i++) beads[i * mx + j] = 1;
    }
    for (int i = 0; i < n; i++)
    {
        int j = 0;
        while (j < mx && beads[i * mx + j] == 1) j++;
        a[i] = j;
    }
}

var x = new[] { 5, 3, 1, 7, 4, 1, 1, 20 };
Console.WriteLine(string.Join(" ", x));
BeadSort(x);
Console.WriteLine(string.Join(" ", x));
