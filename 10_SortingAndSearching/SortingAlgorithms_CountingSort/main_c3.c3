// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void counting_sort_mm(int[] array, int min, int max)
{
    int range = max - min + 1;
    int[] count = mem::new_array(int, range);
    defer mem::free(count);

    foreach (v : array) count[v - min]++;

    usz z = 0;
    for (int i = min; i <= max; i++)
    {
        for (int j = 0; j < count[i - min]; j++)
        {
            array[z++] = i;
        }
    }
}

fn void sort_array(int[] a)
{
    int min = a[0];
    int max = a[0];
    foreach (v : a)
    {
        if (v < min) { min = v; }
        else if (v > max) { max = v; }
    }
    counting_sort_mm(a, min, max);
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
    sort_array(&a);
    show(&a);
}
