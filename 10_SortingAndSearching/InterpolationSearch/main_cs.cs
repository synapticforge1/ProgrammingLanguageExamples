// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.

static long InterpolationSearch(long[] a, long val)
{
    long low = 0, high = a.LongLength - 1;
    while (low <= high && val >= a[low] && val <= a[high])
    {
        if (a[low] == a[high]) return low; // val lies between two equal numbers, so it is that number
        long index = low + (long)((double)(high - low) / (a[high] - a[low]) * (val - a[low]));
        if (a[index] == val) return index;
        if (a[index] < val) low = index + 1;
        else high = index - 1;
    }
    return -1;
}

static void Show(long[] a, long val)
{
    long index = InterpolationSearch(a, val);
    Console.WriteLine(index >= 0 ? $"{val}: index {index}" : $"{val}: not in the list");
}

static void PrintList(long[] a) => Console.WriteLine($"[{string.Join(", ", a)}]");

long[] numbers = [1, 2, 3, 4, 5, 6, 7, 8];
PrintList(numbers);
foreach (long val in new long[] { 6, 1, 8, 0, 9 }) Show(numbers, val);

long[] primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
PrintList(primes);
foreach (long val in new long[] { 2, 3, 13, 29, 31, 1, 12, 40 }) Show(primes, val);

long[] single = [4];
PrintList(single);
Show(single, 4);
