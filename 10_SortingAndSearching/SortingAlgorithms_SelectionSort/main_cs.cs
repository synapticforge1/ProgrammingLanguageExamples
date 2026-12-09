// Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
static void selectionSort(int[] a)
{
    for (int i = 0; i < a.Length - 1; i++)
    {
        int m = i;
        for (int j = i + 1; j < a.Length; j++)
            if (a[j] < a[m]) m = j;
        (a[i], a[m]) = (a[m], a[i]);
    }
}

int[] a = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
System.Console.WriteLine(string.Join(" ", a));
selectionSort(a);
System.Console.WriteLine(string.Join(" ", a));
