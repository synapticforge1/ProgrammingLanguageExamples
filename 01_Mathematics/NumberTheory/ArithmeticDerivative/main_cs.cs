// Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and output format (width 4 and a space per number, "D(10^ 1) / 7 = ..."). See ATTRIBUTION.md.
using System.Numerics;

static BigInteger Derivative(BigInteger k)
{
    if (k < 0) return -Derivative(-k);
    if (k < 2) return 0;
    if (k.IsEven) return 2 * Derivative(k / 2) + k / 2;
    BigInteger m = 3;

    while (m * m <= k && (k % m) != 0)
        m += 2;

    var n = k / m;
    if (m * n != k || m == 1 || n == 1) return 1;
    return n * Derivative(m) + m * Derivative(n);
}

for (var i = -99; i <= 100; i++)
{
    Console.Write($"{Derivative(i),4} ");
    if (i % 10 == 0) Console.WriteLine();
}

Console.WriteLine();
BigInteger p = 1;

for (var n = 1; n <= 20; n++)
{
    p *= 10;
    Console.WriteLine($"D(10^{n,2}) / 7 = {Derivative(p) / 7}");
}
