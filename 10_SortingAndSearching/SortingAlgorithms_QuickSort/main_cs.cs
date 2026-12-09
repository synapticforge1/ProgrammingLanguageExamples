// Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
static void quickSortRange(int[] a, int lo, int hi)
{
    int pivot = a[lo + (hi - lo) / 2], i = lo, j = hi;
    while (i <= j)
    {
        while (a[i] < pivot) i++;
        while (a[j] > pivot) j--;
        if (i <= j) { (a[i], a[j]) = (a[j], a[i]); i++; j--; }
    }
    if (lo < j) quickSortRange(a, lo, j);
    if (i < hi) quickSortRange(a, i, hi);
}

static void quickSort(int[] a) { if (a.Length > 1) quickSortRange(a, 0, a.Length - 1); }

int[] a = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
System.Console.WriteLine(string.Join(" ", a));
quickSort(a);
System.Console.WriteLine(string.Join(" ", a));
