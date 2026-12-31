// Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
static long Ackermann(long m, long n)
{
    if(m > 0)
    {
        if (n > 0)
            return Ackermann(m - 1, Ackermann(m, n - 1));
        else if (n == 0)
            return Ackermann(m - 1, 1);
    }
    else if(m == 0)
    {
        if(n >= 0) 
            return n + 1;
    }

    throw new System.ArgumentOutOfRangeException();
}

for (long m = 0; m <= 4; ++m)
{
    for (long n = 0; n < 5 - m; ++n)
    {
        Console.WriteLine("A({0}, {1}) = {2}", m, n, Ackermann(m, n));
    }
}
