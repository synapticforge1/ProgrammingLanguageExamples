// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. The RC code throws for a negative n; this one catches that and prints None.
using System;

static int Fib(int n)
{
    if (n < 0) throw new ArgumentException("Must be non negativ", "n");

    Func<int, int> fib = null; // Must be known, before we can assign recursively to it.
    fib = p => p > 1 ? fib(p - 2) + fib(p - 1) : p;
    return fib(n);
}

foreach (int n in new[] { -1, 0, 1, 2, 3, 4, 5, 10 })
{
    try
    {
        Console.WriteLine($"Fib({n}) = {Fib(n)}");
    }
    catch (ArgumentException)
    {
        Console.WriteLine($"Fib({n}) = None");
    }
}
