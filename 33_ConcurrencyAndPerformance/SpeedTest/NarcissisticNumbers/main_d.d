// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
import core.time : MonoTime;
import std.algorithm : map, sort;
import std.conv : to;
import std.array : array, join;
import std.stdio : stderr, writefln, writeln;
import std.string : stripLeft;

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

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
struct Sum
{
    enum parts = 4, partDigits = 15, maxDigits = parts * partDigits;
    enum ulong partLimit = 10UL ^^ partDigits;
    ulong[parts] part;

    // What one of each digit in a part is worth: 10^14 to 1. Made by the compiler.
    static immutable ulong[partDigits] unit = () {
        ulong[partDigits] table;
        foreach (i, ref u; table) u = 10UL ^^ (partDigits - 1 - i);
        return table;
    }();

    // This sum + times * power.
    Sum plus(ref const Sum power, int times) const
    {
        Sum result;
        ulong carry = 0;
        foreach_reverse (i; 0 .. parts)
        {
            const value = part[i] + power.part[i] * times + carry;
            carry = value / partLimit;
            result.part[i] = value % partLimit;
        }
        return result;
    }

    int digitAt(int place) const { return cast(int)(part[place / partDigits] / unit[place % partDigits] % 10); }
}

struct Fitting
{
    Sum[10] power;
    byte[10] count;
    int length;
    string[] found; // with zeros in front, so that sorting texts sorts numbers

    string[] search(int maxLen)
    {
        foreach (ref p; power) p.part[$ - 1] = 1;
        foreach (len; 1 .. maxLen + 1)
        {
            length = len;
            foreach (d, ref p; power) p = Sum().plus(p, cast(int) d);
            byte[10] seen;
            fill(9, length, Sum(), 0, seen, 0);
        }
        return found.sort().map!(text => text[0 .. $ - 1].stripLeft("0") ~ text[$ - 1]).array;
    }

    // Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
    // how often each digit is among them, and `small` how many of them are `digit` or less.
    void fill(int digit, int places, Sum total, int fixed, byte[10] seen, int small)
    {
        const top = total.plus(power[digit], places);
        const first = Sum.maxDigits - length; // the place of the first digit; those before it must stay 0
        for (; fixed < Sum.maxDigits; fixed++)
        {
            const d = total.digitAt(fixed);
            if (d != top.digitAt(fixed)) break;
            if (fixed < first)
            {
                if (d != 0) return;
                continue;
            }
            if (d == 0 && fixed == first && length > 1) return;
            seen[d]++;
            if (d > digit ? seen[d] > count[d] : ++small > places) return;
        }
        if (fixed == Sum.maxDigits) // the limits are equal, and every digit fits
        {
            string text;
            foreach (i; 0 .. Sum.maxDigits) text ~= cast(char)('0' + total.digitAt(i));
            found ~= text;
            return;
        }
        small -= seen[digit];
        foreach (times; seen[digit] .. places - small + 1)
        {
            count[digit] = cast(byte) times;
            fill(digit - 1, places - times, total.plus(power[digit], times), fixed, seen, small);
        }
    }
}

string[] byFitting(int maxLen)
{
    Fitting f;
    return f.search(maxLen);
}

void report(T)(string name, T[] function(int) search, int maxLen)
{
    auto start = MonoTime.currTime;
    T[] found = search(maxLen);
    double ms = (MonoTime.currTime - start).total!"nsecs" / 1e6;
    writefln("%s, up to %d digits: %d found", name, maxLen, found.length);
    writeln(found.map!(to!string).join(" "));
    stderr.writefln("%s, up to %d digits: %.3f ms", name, maxLen, ms);
}

void main()
{
    report("Every number, by division", &byDivision, 6);
    report("Every number, by text", &byText, 6);
    report("Each combination of digits", &byCombinations, 6);
    report("Each combination of digits", &byCombinations, 15);
    report("Combinations that still fit", &byFitting, 15);
    report("Combinations that still fit", &byFitting, 60);
}
