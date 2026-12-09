// Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
static void stoogeSortRange(int[] a, int i, int j)
{
    if (a[j] < a[i]) (a[i], a[j]) = (a[j], a[i]);
    if (j - i > 1)
    {
        int t = (j - i + 1) / 3;
        stoogeSortRange(a, i, j - t);
        stoogeSortRange(a, i + t, j);
        stoogeSortRange(a, i, j - t);
    }
}

static void stoogeSort(int[] a) => stoogeSortRange(a, 0, a.Length - 1);

int[] a = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
System.Console.WriteLine(string.Join(" ", a));
stoogeSort(a);
System.Console.WriteLine(string.Join(" ", a));
