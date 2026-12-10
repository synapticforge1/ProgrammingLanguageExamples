// Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void cocktail_sort(int[] a)
{
    usz lo = 0;
    usz hi = a.len - 1;
    bool swapped = true;
    while (swapped)
    {
        swapped = false;
        for (usz i = lo; i < hi; i++)
        {
            if (a[i] > a[i + 1])
            {
                int t = a[i];
                a[i] = a[i + 1];
                a[i + 1] = t;
                swapped = true;
            }
        }
        if (!swapped) break;
        swapped = false;
        hi--;
        for (usz i = hi; i > lo; i--)
        {
            if (a[i - 1] > a[i])
            {
                int t = a[i];
                a[i] = a[i - 1];
                a[i - 1] = t;
                swapped = true;
            }
        }
        lo++;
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
    cocktail_sort(&a);
    show(&a);
}
