// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
// Note (.NET 10): a single C# file is built as a debug program, so a speed test has to ask for optimized code.
#:property Optimize=true
using System.Diagnostics;
using System.Globalization;
using System.Runtime.CompilerServices;

Report("Every number, by division", ByDivision, 6);
Report("Every number, by text", ByText, 6);
Report("Each combination of digits", n => new Combinations().Search(n), 6);
Report("Each combination of digits", n => new Combinations().Search(n), 15);
Report("Combinations that still fit", n => new Fitting().Search(n), 15);
Report("Combinations that still fit", n => new Fitting().Search(n), 60);

// Tests every number; takes the digits off with division and looks their powers up in a table.
static List<long> ByDivision(int maxLen)
{
    var found = new List<long>();
    for (int length = 1; length <= maxLen; length++)
    {
        long[] power = Integers.DigitPowers(length);
        long end = Integers.Power(10, length);
        for (long n = length == 1 ? 0 : end / 10; n < end; n++)
        {
            long total = 0;
            for (long rest = n; rest > 0; rest /= 10) total += power[rest % 10];
            if (total == n) found.Add(n);
        }
    }
    return found;
}

// Tests every number; reads the digits from its text and computes each power again.
static List<long> ByText(int maxLen)
{
    var found = new List<long>();
    long end = Integers.Power(10, maxLen);
    for (long n = 0; n < end; n++)
    {
        string text = n.ToString(CultureInfo.InvariantCulture);
        long total = 0;
        foreach (char c in text) total += Integers.Power(c - '0', text.Length);
        if (total == n) found.Add(n);
    }
    return found;
}

static void Report<T>(string name, Func<int, List<T>> search, int maxLen)
{
    var watch = Stopwatch.StartNew();
    List<T> found = search(maxLen);
    double ms = watch.Elapsed.TotalMilliseconds;
    Console.WriteLine($"{name}, up to {maxLen} digits: {found.Count} found");
    Console.WriteLine(string.Join(" ", found));
    Console.Error.WriteLine(string.Create(CultureInfo.InvariantCulture, $"{name}, up to {maxLen} digits: {ms:F3} ms"));
}

static class Integers
{
    // Math.Pow works with doubles, so this multiplies integers.
    public static long Power(long number, int exponent)
    {
        long result = 1;
        for (int i = 0; i < exponent; i++) result *= number;
        return result;
    }

    public static long[] DigitPowers(int length)
    {
        var power = new long[10];
        for (int d = 0; d < 10; d++) power[d] = Power(d, length);
        return power;
    }
}

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
sealed class Fitting
{
    const int Parts = 4, PartDigits = 15, MaxDigits = Parts * PartDigits;
    const long PartLimit = 1_000_000_000_000_000;

    // What one of each digit in a part is worth: 10^14 to 1.
    static readonly long[] unit = [.. Enumerable.Range(1, PartDigits).Select(i => Integers.Power(10, PartDigits - i))];

    readonly long[][] power = Rows<long>(10, Parts);
    // One row for each digit, made once, so that the search creates no objects.
    readonly long[][] totals = Rows<long>(10, Parts), tops = Rows<long>(10, Parts);
    readonly int[][] seenBefore = Rows<int>(11, 10);
    readonly int[] count = new int[10];
    readonly List<string> found = []; // with zeros in front, so that sorting texts sorts numbers
    int length;

    static T[][] Rows<T>(int rows, int columns) => [.. Enumerable.Range(0, rows).Select(_ => new T[columns])];

    // Sets result to sum + times * power.
    static void Add(long[] sum, long[] power, int times, long[] result)
    {
        long carry = 0;
        for (int i = Parts - 1; i >= 0; i--)
        {
            (carry, result[i]) = Math.DivRem(sum[i] + power[i] * times + carry, PartLimit);
        }
    }

    static int DigitAt(long[] sum, int place) => (int)(sum[place / PartDigits] / unit[place % PartDigits] % 10);

    // Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
    // how often each digit is among them, and `small` how many of them are `digit` or less.
    // The sum so far is in totals[digit].
    void Fill(int digit, int places, int alreadyFixed, int small)
    {
        long[] total = totals[digit], top = tops[digit];
        Add(total, power[digit], places, top);
        int[] seen = seenBefore[digit];
        seenBefore[digit + 1].CopyTo(seen, 0);
        int first = MaxDigits - length; // the place of the first digit; those before it must stay 0
        int place = alreadyFixed;
        for (; place < MaxDigits; place++)
        {
            int d = DigitAt(total, place);
            if (d != DigitAt(top, place)) break;
            if (place < first)
            {
                if (d != 0) return;
                continue;
            }
            if (d == 0 && place == first && length > 1) return;
            seen[d]++;
            if (d > digit ? seen[d] > count[d] : ++small > places) return;
        }
        if (place == MaxDigits) // the limits are equal, and every digit fits
        {
            found.Add(string.Concat(total.Select(part => part.ToString("D15", CultureInfo.InvariantCulture))));
            return;
        }
        small -= seen[digit];
        for (int times = seen[digit]; times <= places - small; times++)
        {
            count[digit] = times;
            Add(total, power[digit], times, totals[digit - 1]);
            Fill(digit - 1, places - times, place, small);
        }
    }

    public List<string> Search(int maxLen)
    {
        var zero = new long[Parts];
        foreach (long[] p in power) p[^1] = 1;
        for (length = 1; length <= maxLen; length++)
        {
            for (int d = 0; d < 10; d++) Add(zero, power[d], d, power[d]);
            Fill(9, length, 0, 0);
        }
        found.Sort(StringComparer.Ordinal);
        return [.. found.Select(text => text[..^1].TrimStart('0') + text[^1])];
    }
}

// Tries each combination of digits once: a sum is narcissistic when its own digits are the combination that made it.
// Unlike Python, this picks how often each digit occurs, and keeps the ten counts in one long, 4 bits per digit. A table
// gives the counts of three digits at a time, so the check is five additions and one comparison, without a branch per digit.
// Note (.NET 10): a method starts as quickly compiled, slow code and is replaced about 100 ms later. This search is over by
// then, so its two busy methods ask for the fast code at once (AggressiveOptimization).
sealed class Combinations
{
    const int MaxLength = 15; // the largest count that fits in 4 bits
    readonly long[] countsOf = new long[1000];
    readonly List<long> found = [];
    long[] power = [];
    long low, high; // the sums with the right number of digits: low <= total < high

    public Combinations()
    {
        for (int i = 0; i < 1000; i++) countsOf[i] = One(i / 100) + One(i / 10 % 10) + One(i % 10);
    }

    // The digit `d`, counted once.
    static long One(int d) => 1L << (4 * d);

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    void Check(long total, long counts)
    {
        if (total < low || total >= high) return;
        long seen = 0, rest = total;
        for (int i = 0; i < MaxLength; i += 3)
        {
            seen += countsOf[rest % 1000];
            rest /= 1000;
        }
        if (seen == counts) found.Add(total);
    }

    // Fills `places` more places with the digits from `digit` down to 0.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    void Extend(int digit, int places, long total, long counts)
    {
        if (digit == 0)
        {
            Check(total, counts + places); // zeros add nothing to the sum
            return;
        }
        for (int left = places; left >= 0; left--)
        {
            Extend(digit - 1, left, total, counts);
            total += power[digit];
            counts += One(digit);
        }
    }

    public List<long> Search(int maxLen)
    {
        for (int length = 1; length <= maxLen; length++)
        {
            power = Integers.DigitPowers(length);
            high = Integers.Power(10, length);
            low = length == 1 ? 0 : high / 10;
            Extend(9, length, 0, MaxLength - length); // the check always reads 15 digits, so count the leading zeros too
        }
        found.Sort();
        return found;
    }
}
