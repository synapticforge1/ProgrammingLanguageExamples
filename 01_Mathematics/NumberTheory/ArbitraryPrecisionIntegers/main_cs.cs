// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared output (main_py.py's line). See ATTRIBUTION.md.
using System;
using System.Numerics;

BigInteger n = BigInteger.Pow(5, (int)BigInteger.Pow(4, (int)BigInteger.Pow(3, 2)));
string result = n.ToString();

Console.WriteLine("5**4**3**2 = {0}...{1} and has {2} digits",
    result.Substring(0, 20),
    result.Substring(result.Length - 20, 20),
    result.Length);
