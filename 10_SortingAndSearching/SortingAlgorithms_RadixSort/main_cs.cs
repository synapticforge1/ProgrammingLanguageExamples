// Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
// Written for this collection from the task description (Rosetta Code has no C# solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
// LSD radix sort (base 10); values are offset by the minimum so negatives work.
static void radixSort(int[] a)
{
    int mn = a.Min(), mx = a.Max();
    var b = new int[a.Length];
    for (long e = 1; ((long)mx - mn) / e > 0; e *= 10)
    {
        var cnt = new int[10];
        foreach (int x in a) cnt[(int)(((x - mn) / e) % 10)]++;
        for (int d = 1; d < 10; d++) cnt[d] += cnt[d - 1];
        for (int i = a.Length - 1; i >= 0; i--) b[--cnt[(int)(((a[i] - mn) / e) % 10)]] = a[i];
        System.Array.Copy(b, a, a.Length);
    }
}

int[] a = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
System.Console.WriteLine(string.Join(" ", a));
radixSort(a);
System.Console.WriteLine(string.Join(" ", a));
