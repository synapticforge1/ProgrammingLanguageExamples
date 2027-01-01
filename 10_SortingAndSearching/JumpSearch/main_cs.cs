// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.

static long JumpSearch(long[] a, long val)
{
    long length = a.LongLength;
    long jump = (long)Math.Sqrt(length);
    long left = 0, right = 0;
    while (left < length && a[left] <= val)
    {
        right = Math.Min(length - 1, left + jump);
        if (a[left] <= val && a[right] >= val) break;
        left += jump;
    }
    if (left >= length || a[left] > val) return -1;
    right = Math.Min(length - 1, right);
    for (long i = left; i <= right && a[i] <= val; i++)
    {
        if (a[i] == val) return i;
    }
    return -1;
}

static void Show(long[] a, long val)
{
    long index = JumpSearch(a, val);
    Console.WriteLine(index >= 0 ? $"{val}: index {index}" : $"{val}: not in the list");
}

static void PrintList(long[] a) => Console.WriteLine($"[{string.Join(", ", a)}]");

long[] numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9];
PrintList(numbers);
foreach (long val in new long[] { 5, 1, 9, 0, 10 }) Show(numbers, val);

long[] primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
PrintList(primes);
foreach (long val in new long[] { 2, 3, 13, 29, 31, 1, 12, 40 }) Show(primes, val);
