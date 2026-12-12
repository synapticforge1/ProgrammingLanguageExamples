// Rosetta Code: Sorting algorithms/Pancake sort - https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void do_flip(int[] list, int num)
{
    int i = 0;
    while (i < num - 1)
    {
        num--;
        int swap = list[i];
        list[i] = list[num];
        list[num] = swap;
        i++;
    }
}

fn int pancake_sort(int[] list)
{
    if (list.len < 2) return 0;
    int moves = 0;
    for (int i = (int)list.len; i > 1; i--)
    {
        int max_num_pos = 0;
        for (int a = 0; a < i; a++)
        {
            if (list[a] > list[max_num_pos]) max_num_pos = a;
        }
        if (max_num_pos == i - 1) continue;
        if (max_num_pos != 0)
        {
            moves++;
            do_flip(list, max_num_pos + 1);
        }
        moves++;
        do_flip(list, i);
    }
    return moves;
}

fn void print_array(int[] a)
{
    foreach (i, v : a)
    {
        io::print(v);
        io::print(i == a.len - 1 ? "\n" : " ");
    }
}

fn void main()
{
    int[10] list = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
    print_array(&list);
    pancake_sort(&list);
    print_array(&list);
}
