// Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void swap_at(int[] a, usz i, usz j)
{
    int t = a[i];
    a[i] = a[j];
    a[j] = t;
}

fn void reverse_from(int[] a, usz lo, usz hi)
{
    while (lo < hi)
    {
        swap_at(a, lo, hi);
        lo++;
        hi--;
    }
}

// Advance a to its next permutation in lexicographic order; the last one wraps to the first.
fn void next_permutation(int[] a)
{
    int n = (int)a.len;
    int i = n - 2;
    while (i >= 0 && a[i] >= a[i + 1])
    {
        i--;
    }
    if (i < 0)
    {
        reverse_from(a, 0, a.len - 1);
        return;
    }
    int j = n - 1;
    while (a[j] <= a[i])
    {
        j--;
    }
    swap_at(a, (usz)i, (usz)j);
    reverse_from(a, (usz)i + 1, a.len - 1);
}

fn bool in_order(int[] a)
{
    for (usz i = 1; i < a.len; i++)
    {
        if (a[i - 1] > a[i]) return false;
    }
    return true;
}

fn void permutation_sort(int[] a)
{
    while (!in_order(a))
    {
        next_permutation(a);
    }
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
    int[8] a = { 4, 65, 2, -31, 0, 99, 2, 83 };
    show(&a);
    permutation_sort(&a);
    show(&a);
}
