// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
static int BinarySearch(ReadOnlySpan<long> lys, long val)
{
    int first = 0;
    int last = lys.Length - 1;
    int index = -1;
    while (first <= last && index == -1)
    {
        int mid = (first + last) / 2;
        if (lys[mid] == val) index = mid;
        else if (val < lys[mid]) last = mid - 1;
        else first = mid + 1;
    }
    return index;
}

static int ExponentialSearch(long[] lys, long val)
{
    if (lys[0] == val) return 0;
    int index = 1;
    while (index < lys.Length && lys[index] <= val) index *= 2;
    return BinarySearch(lys.AsSpan(0, Math.Min(index, lys.Length)), val);
}

static void Show(long[] lys, long val)
{
    int index = ExponentialSearch(lys, val);
    Console.WriteLine(index >= 0 ? $"{val}: index {index}" : $"{val}: not in the list");
}

long[] numbers = [1, 2, 3, 4, 5, 6, 7, 8];
Console.WriteLine($"[{string.Join(", ", numbers)}]");
foreach (long val in new long[] { 3, 1, 8, 0, 9 }) Show(numbers, val);

long[] primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
Console.WriteLine($"[{string.Join(", ", primes)}]");
foreach (long val in new long[] { 2, 3, 13, 29, 31, 1, 12, 40 }) Show(primes, val);
