// Rosetta Code: Sorting algorithms/Gnome sort - https://rosettacode.org/wiki/Sorting_algorithms/Gnome_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void gnome_sort(int[] a)
{
    usz i = 1;
    usz j = 2;
    while (i < a.len)
    {
        if (a[i - 1] > a[i])
        {
            int t = a[i - 1];
            a[i - 1] = a[i];
            a[i] = t;
            i--;
            if (i > 0) continue;
        }
        i = j++;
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
    gnome_sort(&a);
    show(&a);
}
