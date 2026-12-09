// Rosetta Code: Sorting algorithms/Insertion sort - https://rosettacode.org/wiki/Sorting_algorithms/Insertion_sort
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
static void insertion_sort(int[] a, int n)
{
    int i = 1;
    while (i < n) {
        int x = a[i];
        int j = i - 1;
        while ((j >= 0) && (a[j] > x)) {
            a[j + 1] = a[j];
            j = j - 1;
        }
        a[j + 1] = x;
        i = i + 1;
    }
}

int[] data = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
int n = data.Length;
System.Console.WriteLine(string.Join(" ", data));
insertion_sort(data, n);
System.Console.WriteLine(string.Join(" ", data));
