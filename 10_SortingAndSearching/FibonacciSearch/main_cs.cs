// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
static int FibonacciSearch(long[] lys, long val)
{
    int fibMMinus2 = 0;
    int fibMMinus1 = 1;
    int fibM = fibMMinus1 + fibMMinus2;
    while (fibM < lys.Length)
    {
        fibMMinus2 = fibMMinus1;
        fibMMinus1 = fibM;
        fibM = fibMMinus1 + fibMMinus2;
    }
    int index = -1;
    while (fibM > 1)
    {
        int i = Math.Min(index + fibMMinus2, lys.Length - 1);
        if (lys[i] < val)
        {
            fibM = fibMMinus1;
            fibMMinus1 = fibMMinus2;
            fibMMinus2 = fibM - fibMMinus1;
            index = i;
        }
        else if (lys[i] > val)
        {
            fibM = fibMMinus2;
            fibMMinus1 = fibMMinus1 - fibMMinus2;
            fibMMinus2 = fibM - fibMMinus1;
        }
        else
        {
            return i;
        }
    }
    if (fibMMinus1 != 0 && index < lys.Length - 1 && lys[index + 1] == val) return index + 1;
    return -1;
}

static void Show(long[] lys, long val)
{
    int index = FibonacciSearch(lys, val);
    Console.WriteLine(index >= 0 ? $"{val}: index {index}" : $"{val}: not in the list");
}

long[] numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];
Console.WriteLine($"[{string.Join(", ", numbers)}]");
foreach (long val in new long[] { 6, 1, 11, 0, 12 }) Show(numbers, val);

long[] primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
Console.WriteLine($"[{string.Join(", ", primes)}]");
foreach (long val in new long[] { 2, 3, 13, 29, 31, 1, 12, 40 }) Show(primes, val);
