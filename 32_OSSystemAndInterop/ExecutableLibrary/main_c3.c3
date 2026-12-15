// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
import std::io;

// ---- the library ----
// Fills seq (a caller-supplied buffer) with the sequence and returns its length.
fn usz hailstone(long n, long[] seq)
{
    usz len = 0;
    seq[len++] = n;
    while (n > 1)
    {
        if (n & 1 == 1)
        {
            n = 3 * n + 1;
        }
        else
        {
            n /= 2;
        }
        seq[len++] = n;
    }
    return len;
}

// The library's own demo.
fn void library_main()
{
    long[1000] buf;
    usz len = hailstone(27, &buf);
    io::printfn("hailstone(27) has %d elements, starts with [%d, %d, %d, %d] and ends with [%d, %d, %d, %d].",
        len, buf[0], buf[1], buf[2], buf[3], buf[len - 4], buf[len - 3], buf[len - 2], buf[len - 1]);

    usz max_len = 0;
    long max_n = 0;
    for (long i = 1; i < 100000; i++)
    {
        len = hailstone(i, &buf);
        if (len > max_len)
        {
            max_len = len;
            max_n = i;
        }
    }
    io::printfn("Maximum length %d was found for hailstone(%d) for numbers <100,000", max_len, max_n);
}

// ---- the client ----
fn void main()
{
    library_main();

    long upto = 100000;
    long[1000] buf;
    int[1000] freq;
    for (long n = 1; n < upto; n++)
    {
        freq[hailstone(n, &buf)]++;
    }
    long best_len = 0;
    int best = 0;
    foreach (k, c : freq)
    {
        if (c > best)
        {
            best = c;
            best_len = k;
        }
    }
    io::printfn("The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<%d, is %d. It occurs %d times.", upto, best_len, best);
}
