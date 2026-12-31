// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data (RC's isqrt kept; the tables are main_py.py's, with a commatize helper). See ATTRIBUTION.md.
using System;
using static System.Console;
using BI = System.Numerics.BigInteger;

class Program {

    static BI isqrt(BI x) { BI q = 1, r = 0, t; while (q <= x) q <<= 2; while (q > 1) {
        q >>= 2; t = x - r - q; r >>= 1; if (t >= 0) { x = t; r += q; } } return r; }

    static string commatize(BI n) {
        string s = n.ToString(); string o = "";
        for (int i = 0; i < s.Length; i++) { if (i > 0 && (s.Length - i) % 3 == 0) o += ","; o += s[i]; }
        return o;
    }

    static void Main() {
        OutputEncoding = new System.Text.UTF8Encoding(false);
        WriteLine("The integer square root of integers from 0 to 65 are:");
        for (int n = 0; n <= 65; ++n) Write("{0} ", isqrt(n));
        WriteLine();
        WriteLine("\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:");
        WriteLine("power                                    7 ^ power                                                 integer square root");
        WriteLine("----- --------------------------------------------------------------------------------- -----------------------------------------");
        BI p = 7; for (int n = 1; n <= 73; n += 2, p *= 49)
            WriteLine("{0,2} {1,84}   {2,41}", n, commatize(p), commatize(isqrt(p)));
    }
}
