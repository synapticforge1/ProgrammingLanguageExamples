// Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module shellsort;
import std::io;

fn void shell_sort(int[] a)
{
    for (usz h = a.len / 2; h > 0; h /= 2)
    {
        for (usz i = h; i < a.len; i++)
        {
            int t = a[i];
            usz j = i;
            while (j >= h && t < a[j - h])
            {
                a[j] = a[j - h];
                j -= h;
            }
            a[j] = t;
        }
    }
}

fn void show(int[] a)
{
    foreach (i, v : a)
    {
        if (i > 0) io::print(" ");
        io::print(v);
    }
    io::printn("");
}

fn void main()
{
    int[10] a = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
    show(&a);
    shell_sort(&a);
    show(&a);
}
