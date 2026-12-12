// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

int printed = 0;

fn void cartesian_product(int[][] sets, int[] current, usz times)
{
    if (times == sets.len)
    {
        if (printed++ > 0) io::print(", ");
        io::print("[");
        foreach (i, v : current)
        {
            if (i > 0) io::print(", ");
            io::printf("%d", v);
        }
        io::print("]");
    }
    else
    {
        foreach (v : sets[times])
        {
            current[times] = v;
            cartesian_product(sets, current, times + 1);
        }
    }
}

fn void print_set(int[] set)
{
    io::print("[");
    foreach (j, v : set)
    {
        if (j > 0) io::print(", ");
        io::printf("%d", v);
    }
    io::print("]");
}

fn void run(int[][] sets)
{
    int[8] current;
    foreach (i, s : sets)
    {
        if (i > 0) io::print(" x ");
        print_set(s);
    }
    io::print("\n[");
    printed = 0;
    cartesian_product(sets, current[:sets.len], 0);
    io::print("]\n\n");
}

fn void main()
{
    int[2] a1 = { 1, 2 };
    int[2] a2 = { 3, 4 };
    int[1] e = { 0 };
    int[2] b1 = { 1776, 1789 };
    int[2] b2 = { 7, 12 };
    int[3] b3 = { 4, 14, 23 };
    int[2] b4 = { 0, 1 };
    int[3] c1 = { 1, 2, 3 };
    int[1] c2 = { 30 };
    int[2] c3 = { 500, 100 };

    run({ a1[:2], a2[:2] });
    run({ a2[:2], a1[:2] });
    run({ a1[:2], e[:0] });
    run({ e[:0], a1[:2] });
    run({ b1[:2], b2[:2], b3[:3], b4[:2] });
    run({ c1[:3], c2[:1], c3[:2] });
    run({ c1[:3], e[:0], c3[:2] });
}
