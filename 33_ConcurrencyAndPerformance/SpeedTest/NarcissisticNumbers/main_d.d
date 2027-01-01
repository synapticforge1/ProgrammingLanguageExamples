// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The results go to stdout, the times to stderr.
import core.time : MonoTime;
import std.algorithm : sort;
import std.conv : to;
import std.stdio : stderr, writefln;

// Tests every number; takes the digits off with division and looks their powers up in a table.
long[] byDivision(int maxLen)
{
    long[] found;
    foreach (length; 1 .. maxLen + 1)
    {
        long[10] power;
        foreach (d, ref p; power) p = (cast(long) d) ^^ length;
        foreach (n; (length == 1 ? 0 : 10L ^^ (length - 1)) .. 10L ^^ length)
        {
            long total = 0;
            for (long rest = n; rest > 0; rest /= 10) total += power[rest % 10];
            if (total == n) found ~= n;
        }
    }
    return found;
}

// Tests every number; reads the digits from its text and computes each power again.
long[] byText(int maxLen)
{
    long[] found;
    foreach (n; 0 .. 10L ^^ maxLen)
    {
        string text = n.to!string;
        long total = 0;
        foreach (c; text) total += (cast(long)(c - '0')) ^^ text.length;
        if (total == n) found ~= n;
    }
    return found;
}

// Tries each combination of digits once: a sum is narcissistic when its own digits are the combination that made it.
// Unlike Python, a step chooses how often one digit occurs, and the ten digit counts are packed into one ulong, 4 bits each.
// A table gives the packed counts of three digits at once, so the check is a few additions and one comparison.
struct Combinations
{
    enum width = 15;         // every sum is read as 15 digits, with zeros in front
    ulong[1000] countsOf;    // the packed digit counts of 000 to 999
    long[10] power;
    int length;
    long[] found;

    static ulong one(size_t digit) { return 1UL << (4 * digit); }

    long[] search(int maxLen)
    {
        foreach (i, ref counts; countsOf) counts = one(i % 10) + one(i / 10 % 10) + one(i / 100);
        foreach (len; 1 .. maxLen + 1)
        {
            length = len;
            foreach (d, ref p; power) p = (cast(long) d) ^^ length;
            extend(length, 9, 0, width - length);
        }
        found.sort();
        return found;
    }

    // Fills `places` more places with the digits from `digit` down to 0.
    void extend(int places, int digit, long total, ulong counts)
    {
        foreach_reverse (left; 0 .. places + 1)
        {
            // After the ones, the places that are left hold zeros, which add nothing to the sum.
            if (digit == 1) check(total, counts + left);
            else extend(left, digit - 1, total, counts);
            total += power[digit];
            counts += one(digit);
        }
    }

    void check(long total, ulong counts)
    {
        uint low = cast(uint)(total % 1_000_000_000), high = cast(uint)(total / 1_000_000_000);
        ulong own = countsOf[low % 1000] + countsOf[low / 1000 % 1000] + countsOf[low / 1_000_000]
            + countsOf[high % 1000] + countsOf[high / 1000 % 1000];
        // The counts include the zeros in front, so the length is tested too.
        if (own == counts && total.to!string.length == length) found ~= total;
    }
}

long[] byCombinations(int maxLen)
{
    Combinations c;
    return c.search(maxLen);
}

void report(string name, long[] function(int) search, int maxLen)
{
    auto start = MonoTime.currTime;
    long[] found = search(maxLen);
    double ms = (MonoTime.currTime - start).total!"nsecs" / 1e6;
    writefln("%s, up to %d digits: %d found", name, maxLen, found.length);
    writefln("%(%d %)", found);
    stderr.writefln("%s, up to %d digits: %.3f ms", name, maxLen, ms);
}

void main()
{
    report("Every number, by division", &byDivision, 6);
    report("Every number, by text", &byText, 6);
    report("Each combination of digits", &byCombinations, 6);
    report("Each combination of digits", &byCombinations, 15);
}
