// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void bubble_sort(int[] a)
{
    usz j = a.len;
    bool s = true;
    while (s)
    {
        s = false;
        for (usz i = 1; i < j; i++)
        {
            if (a[i] < a[i - 1])
            {
                int t = a[i];
                a[i] = a[i - 1];
                a[i - 1] = t;
                s = true;
            }
        }
        j--;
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
    bubble_sort(&a);
    show(&a);
}
