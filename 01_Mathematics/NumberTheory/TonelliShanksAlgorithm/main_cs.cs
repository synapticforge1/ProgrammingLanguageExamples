// Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: a file-based program (top-level statements, the Ts function as a local function), the test pairs are decimal strings printed like main_py.py.
using System;
using System.Numerics;

Console.OutputEncoding = new System.Text.UTF8Encoding(false);

string[][] pairs = {
    new[] { "10", "13" },
    new[] { "56", "101" },
    new[] { "1030", "10009" },
    new[] { "44402", "100049" },
    new[] { "665820697", "1000000009" },
    new[] { "881398088036", "1000000000039" },
    new[] { "41660815127637347468140745042827704103445750172002", "100000000000000000000000000000000000000000000000577" },
};

foreach (var pair in pairs) {
    BigInteger n = BigInteger.Parse(pair[0]);
    BigInteger p = BigInteger.Parse(pair[1]);
    var (root1, root2, exists) = Ts(n, p);
    Console.WriteLine("n = {0} p = {1}", n, p);
    if (exists) {
        Console.WriteLine("\t  roots : {0} {1}", root1, root2);
    } else {
        Console.WriteLine("\t  no solution exists");
    }
}

static (BigInteger, BigInteger, bool) Ts(BigInteger n, BigInteger p) {
    if (BigInteger.ModPow(n, (p - 1) / 2, p) != 1) {
        return (0, 0, false);
    }

    BigInteger q = p - 1;
    BigInteger ss = 0;
    while ((q & 1) == 0) {
        ss = ss + 1;
        q = q >> 1;
    }

    if (ss == 1) {
        BigInteger r1 = BigInteger.ModPow(n, (p + 1) / 4, p);
        return (r1, p - r1, true);
    }

    BigInteger z = 2;
    while (BigInteger.ModPow(z, (p - 1) / 2, p) != p - 1) {
        z = z + 1;
    }
    BigInteger c = BigInteger.ModPow(z, q, p);
    BigInteger r = BigInteger.ModPow(n, (q + 1) / 2, p);
    BigInteger t = BigInteger.ModPow(n, q, p);
    BigInteger m = ss;

    while (true) {
        if (t == 1) {
            return (r, p - r, true);
        }
        BigInteger i = 0;
        BigInteger zz = t;
        while (zz != 1 && i < (m - 1)) {
            zz = zz * zz % p;
            i = i + 1;
        }
        BigInteger b = c;
        BigInteger e = m - i - 1;
        while (e > 0) {
            b = b * b % p;
            e = e - 1;
        }
        r = r * b % p;
        c = b * b % p;
        t = t * c % p;
        m = i;
    }
}
