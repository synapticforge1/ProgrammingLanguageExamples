// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Transliterated from main_go.go (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
import std.stdio;

// ---- the library ----
long[] hailstone(long n, long[] recycle = null)
{
    auto seq = recycle;
    seq.length = 0;
    seq.assumeSafeAppend();
    seq ~= n;
    while (n > 1)
    {
        n = (n & 1) ? 3 * n + 1 : n / 2;
        seq ~= n;
    }
    return seq;
}

// The library's own demo.
void libraryMain()
{
    auto h = hailstone(27);
    writefln("hailstone(27) has %d elements, starts with %s and ends with %s.", h.length, h[0 .. 4], h[$ - 4 .. $]);
    size_t maxLen = 0;
    long maxN = 0;
    long[] buf;
    foreach (i; 1 .. 100_000)
    {
        buf = hailstone(i, buf);
        if (buf.length > maxLen)
        {
            maxLen = buf.length;
            maxN = i;
        }
    }
    writefln("Maximum length %d was found for hailstone(%d) for numbers <100,000", maxLen, maxN);
}

// ---- the client ----
void main()
{
    libraryMain();

    enum upto = 100_000;
    size_t[size_t] freq;
    long[] buf;
    foreach (n; 1 .. upto)
    {
        buf = hailstone(n, buf);
        freq[buf.length]++;
    }
    size_t bestLen = 0, best = 0;
    foreach (len, count; freq)
    {
        if (count > best)
        {
            best = count;
            bestLen = len;
        }
    }
    writefln("The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<%d, is %d. It occurs %d times.", upto, bestLen, best);
}
