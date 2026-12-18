// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

// Park-Miller "minstd" generator, the same in every language: state starts at 1.
ulong state = 1;

fn int irand(int n)
{
    state = state * 48271 % 2147483647;
    return (int)(state % (ulong)n);
}

fn int one_of_n(int n)
{
    int r = 0;
    for (int i = 1; i < n; i++)
    {
        if (irand(i + 1) == 0) r = i;
    }
    return r;
}

fn void main()
{
    int[10] bins;
    for (int t = 0; t < 1000000; t++) bins[one_of_n(10)]++;
    io::print("[");
    foreach (i, v : bins)
    {
        if (i > 0) io::print(", ");
        io::printf("%d", v);
    }
    io::printn("]");
}
