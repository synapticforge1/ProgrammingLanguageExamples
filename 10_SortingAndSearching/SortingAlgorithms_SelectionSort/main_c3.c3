// Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void selection_sort(int[] a)
{
    for (usz i = 0; i < a.len; i++)
    {
        usz m = i;
        for (usz j = i; j < a.len; j++)
        {
            if (a[j] < a[m])
            {
                m = j;
            }
        }
        int t = a[i];
        a[i] = a[m];
        a[m] = t;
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
    int[10] a = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
    show(&a);
    selection_sort(&a);
    show(&a);
}
