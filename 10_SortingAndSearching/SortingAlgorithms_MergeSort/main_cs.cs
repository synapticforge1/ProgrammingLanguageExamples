// Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
static void merge_sort_rec(int[] a, int[] b, int lo, int hi)
{
    if ((hi - lo) < 2) {
        return;
    }
    int mid = (lo + hi) / 2;
    merge_sort_rec(a, b, lo, mid);
    merge_sort_rec(a, b, mid, hi);
    int i = lo;
    int j = mid;
    int k = lo;
    while (k < hi) {
        if ((i < mid) && ((j >= hi) || (a[i] <= a[j]))) {
            b[k] = a[i];
            i = i + 1;
        } else {
            b[k] = a[j];
            j = j + 1;
        }
        k = k + 1;
    }
    k = lo;
    while (k < hi) {
        a[k] = b[k];
        k = k + 1;
    }
}

static void merge_sort(int[] a, int n)
{
    int[] b = new int[n];
    merge_sort_rec(a, b, 0, n);
}

int[] data = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
int n = data.Length;
System.Console.WriteLine(string.Join(" ", data));
merge_sort(data, n);
System.Console.WriteLine(string.Join(" ", data));
