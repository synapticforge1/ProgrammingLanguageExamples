// Rosetta Code: Sorting algorithms/Heapsort - https://rosettacode.org/wiki/Sorting_algorithms/Heapsort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void sift_down(int[] a, int start, int last)
{
    int root = start;
    while (root * 2 + 1 <= last)
    {
        int child = root * 2 + 1;
        int target = root;
        if (a[target] < a[child]) target = child;
        if (child + 1 <= last && a[target] < a[child + 1]) target = child + 1;
        if (target == root) return;
        int t = a[root];
        a[root] = a[target];
        a[target] = t;
        root = target;
    }
}

fn void heap_sort(int[] a)
{
    int n = (int)a.len;
    for (int start = (n - 2) / 2; start >= 0; start--)
    {
        sift_down(a, start, n - 1);
    }
    for (int last = n - 1; last > 0; last--)
    {
        int t = a[0];
        a[0] = a[last];
        a[last] = t;
        sift_down(a, 0, last - 1);
    }
}

fn void print_all(int[] a)
{
    foreach (i, v : a)
    {
        if (i > 0) io::print(" ");
        io::printf("%d", v);
    }
    io::printn("");
}

fn void main()
{
    int[10] data = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
    print_all(&data);
    heap_sort(&data);
    print_all(&data);
}
