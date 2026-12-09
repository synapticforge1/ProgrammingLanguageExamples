// Rosetta Code: Sorting algorithms/Heapsort - https://rosettacode.org/wiki/Sorting_algorithms/Heapsort
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
static void sift_down(int[] a, int start, int last)
{
    int root = start;
    while (((root * 2) + 1) <= last) {
        int child = (root * 2) + 1;
        int target = root;
        if (a[target] < a[child]) {
            target = child;
        }
        if (((child + 1) <= last) && (a[target] < a[child + 1])) {
            target = child + 1;
        }
        if (target == root) {
            return;
        }
        {
            int swap_t = a[root];
            a[root] = a[target];
            a[target] = swap_t;
        }
        root = target;
    }
}

static void heap_sort(int[] a, int n)
{
    int start = (n - 2) / 2;
    while (start >= 0) {
        sift_down(a, start, n - 1);
        start = start - 1;
    }
    int last = n - 1;
    while (last > 0) {
        {
            int swap_t = a[0];
            a[0] = a[last];
            a[last] = swap_t;
        }
        last = last - 1;
        sift_down(a, 0, last);
    }
}

int[] data = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
int n = data.Length;
System.Console.WriteLine(string.Join(" ", data));
heap_sort(data, n);
System.Console.WriteLine(string.Join(" ", data));
