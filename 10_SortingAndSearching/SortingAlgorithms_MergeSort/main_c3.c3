// Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void merge(int[] a, usz n, usz m)
{
    int[] x = mem::new_array(int, (sz)n);
    usz i = 0;
    usz j = m;
    for (usz k = 0; k < n; k++)
    {
        if (j == n) { x[k] = a[i++]; }
        else if (i == m) { x[k] = a[j++]; }
        else if (a[j] < a[i]) { x[k] = a[j++]; }
        else { x[k] = a[i++]; }
    }
    for (i = 0; i < n; i++)
    {
        a[i] = x[i];
    }
    free(x);
}

fn void merge_sort(int[] a, usz n)
{
    if (n < 2) return;
    usz m = n / 2;
    merge_sort(a[:m], m);
    merge_sort(a[m:n - m], n - m);
    merge(a, n, m);
}

fn void show(int[] a)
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
    int[10] a = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
    show(&a);
    merge_sort(&a, a.len);
    show(&a);
}
