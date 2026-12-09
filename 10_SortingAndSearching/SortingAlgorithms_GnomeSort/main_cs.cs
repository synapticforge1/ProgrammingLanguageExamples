// Rosetta Code: Sorting algorithms/Gnome sort - https://rosettacode.org/wiki/Sorting_algorithms/Gnome_sort
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
static void gnome_sort(int[] a, int n)
{
    int i = 1;
    int j = 2;
    while (i < n) {
        if (a[i - 1] <= a[i]) {
            i = j;
            j = j + 1;
        } else {
            {
                int swap_t = a[i - 1];
                a[i - 1] = a[i];
                a[i] = swap_t;
            }
            i = i - 1;
            if (i == 0) {
                i = j;
                j = j + 1;
            }
        }
    }
}

int[] data = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
int n = data.Length;
System.Console.WriteLine(string.Join(" ", data));
gnome_sort(data, n);
System.Console.WriteLine(string.Join(" ", data));
