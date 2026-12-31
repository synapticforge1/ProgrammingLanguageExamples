// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the RC code used doubles (17 digits); the shared output has 50 decimals, so the fraction is held exactly as P/Q
// (the backward loop temp = b / (a + temp) becomes P, Q = b*Q, a*Q + P with BigInteger) and the 50 digits come from one long division, rounded half to even.
using System;
using System.Numerics;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);

static string Calc(Func<int, (int, int)> f, int n)
{
    BigInteger p = 0, q = 1;
    for (int ni = n; ni >= 1; ni--)
    {
        var (a, b) = f(ni);
        BigInteger np = b * q;
        q = a * q + p;
        p = np;
    }
    BigInteger r = f(0).Item1 * q + p;
    BigInteger quo = BigInteger.DivRem(r * BigInteger.Pow(10, 50), q, out BigInteger rem);
    int c = (rem * 2).CompareTo(q);
    if (c > 0 || (c == 0 && !quo.IsEven)) quo += 1;
    string s = quo.ToString().PadLeft(51, '0');
    return s.Substring(0, s.Length - 50) + "." + s.Substring(s.Length - 50);
}

Func<int, (int, int)>[] fs =
{
    n => (n > 0 ? 2 : 1, 1),
    n => (n > 0 ? n : 2, n > 1 ? n - 1 : 1),
    n => (n > 0 ? 6 : 3, (2 * n - 1) * (2 * n - 1)),
};
string[] names = { "sqrt(2) ~ ", "e       ~ ", "pi      ~ " };
for (int i = 0; i < 3; i++) Console.WriteLine(names[i] + Calc(fs[i], 200));
