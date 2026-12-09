// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Transliterated from main_c.c (Rosetta Code's C# section has no standalone program for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
static void BubbleSort(int[] a)
{
    int n = a.Length;
    bool swapped = true;
    while (swapped)
    {
        swapped = false;
        for (int i = 1; i < n; i++)
        {
            if (a[i] < a[i - 1])
            {
                (a[i], a[i - 1]) = (a[i - 1], a[i]);
                swapped = true;
            }
        }
        n--;
    }
}

int[] a = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
System.Console.WriteLine(string.Join(" ", a));
BubbleSort(a);
System.Console.WriteLine(string.Join(" ", a));
