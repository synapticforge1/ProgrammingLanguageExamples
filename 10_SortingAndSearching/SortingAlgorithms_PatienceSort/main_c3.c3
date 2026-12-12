// Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int[] patience_sort(int[] arr, int size)
{
    int[] decks = mem::new_array(int, (sz)size * size);
    int[] count = mem::new_array(int, (sz)size);
    int[] sorted = mem::new_array(int, (sz)size);

    for (int i = 0; i < size; i++)
    {
        for (int j = 0; j < size; j++)
        {
            if (count[j] == 0 || decks[j * size + count[j] - 1] >= arr[i])
            {
                decks[j * size + count[j]] = arr[i];
                count[j]++;
                break;
            }
        }
    }

    int min = decks[count[0] - 1];
    int picked = 0;

    for (int i = 0; i < size; i++)
    {
        for (int j = 0; j < size; j++)
        {
            if (count[j] > 0 && decks[j * size + count[j] - 1] < min)
            {
                min = decks[j * size + count[j] - 1];
                picked = j;
            }
        }
        sorted[i] = min;
        count[picked]--;

        for (int j = 0; j < size; j++)
        {
            if (count[j] > 0)
            {
                min = decks[j * size + count[j] - 1];
                picked = j;
                break;
            }
        }
    }

    free(decks);
    free(count);
    return sorted;
}

fn void print_array(int[] a)
{
    foreach (i, v : a)
    {
        io::printf("%d%s", v, i == a.len - 1 ? "\n" : " ");
    }
}

fn void main()
{
    int[10] arr = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
    print_array(&arr);
    int[] sorted = patience_sort(&arr, 10);
    print_array(sorted);
    free(sorted);
}
