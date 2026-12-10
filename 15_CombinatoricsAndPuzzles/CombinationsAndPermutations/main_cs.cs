// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Globalization;
using System.Numerics;

// Doubles are printed for the arguments to match the shared output (the Python version works in floats).
static string D(int v) => ((double)v).ToString("0.0", CultureInfo.InvariantCulture);

static BigInteger Permutation(int n, int k)
{
    BigInteger result = BigInteger.One;
    for (int i = n; i >= n - k + 1; i--)
    {
        result = result * i;
    }
    return result;
}

static BigInteger Combination(int n, int k)
{
    // Select value with smallest intermediate results
    // combination(n, k) = combination(n, n-k)
    if (n - k < k)
    {
        k = n - k;
    }
    BigInteger result = Permutation(n, k);
    while (k > 0)
    {
        result = result / k;
        k--;
    }
    return result;
}

for (int j = 1; j < 12; j++)
{
    Console.WriteLine($"P({D(12)},{D(j)}) = {Permutation(12, j)}");
}
for (int k = 10; k < 60; k += 10)
{
    Console.WriteLine($"C({D(60)},{D(k)}) = {Combination(60, k)}");
}
