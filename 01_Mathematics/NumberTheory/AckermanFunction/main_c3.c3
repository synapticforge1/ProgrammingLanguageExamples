// Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int ackermann(int m, int n)
{
    if (m == 0) return n + 1;
    if (n == 0) return ackermann(m - 1, 1);
    return ackermann(m - 1, ackermann(m, n - 1));
}

fn void main()
{
    for (int m = 0; m <= 4; m++)
    {
        for (int n = 0; n < 5 - m; n++)
        {
            io::printfn("A(%d, %d) = %d", m, n, ackermann(m, n));
        }
    }
}
