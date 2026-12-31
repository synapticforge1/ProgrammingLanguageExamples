// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Globalization;
using System.Numerics;

static List<BigInteger> GenerateFibonacci(int n)
{
    var fib = new List<BigInteger> { 1, 1 };
    for (int i = 2; i < n; i++)
        fib.Add(fib[i - 2] + fib[i - 1]);
    return fib;
}

var numbers = GenerateFibonacci(1000);

var firstDigits = new int[10];
foreach (var number in numbers)
    firstDigits[number.ToString()[0] - '0']++;

Console.WriteLine($"{"digit",-12}{"actual",-12}{"expected",-12}");
for (int i = 1; i < 10; i++)
{
    double actual = (double)firstDigits[i] / numbers.Count;
    double expected = Math.Log10(1 + 1.0 / i);
    Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"{i,-12}{actual,-12:F6}{expected,-12:F6}"));
}
