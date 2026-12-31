// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for the shared test data: its BigRational comes from a separate Numerics library, so exact values use System.Numerics.BigInteger. See ATTRIBUTION.md.
// The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).
using System;
using System.Numerics;
using static Task1;
using static Task2;
using static Task3;

Console.OutputEncoding = new System.Text.UTF8Encoding(false);
WrongConvergence();
ChaoticBankSociety();
SiegfriedRump();

static class Common
{
    public static BigInteger Pow10(int n) => BigInteger.Pow(10, n);

    // num / den with 16 decimals, half up
    public static string Ratio16(BigInteger num, BigInteger den)
    {
        bool neg = num.Sign * den.Sign < 0;
        BigInteger d = BigInteger.Abs(den);
        BigInteger q = (BigInteger.Abs(num) * Pow10(16) * 2 + d) / (d * 2);
        string t = q.ToString().PadLeft(17, '0');
        return (neg && !q.IsZero ? "-" : "") + t.Substring(0, t.Length - 16) + "." + t.Substring(t.Length - 16);
    }
}

static class Task1
{
    public static void WrongConvergence()
    {
        // v(n) = N(n) / N(n-1) with N(k+1) = 111 N(k) - 1130 N(k-1) + 3000 N(k-2): the same sequence, in exact integers
        var nn = new BigInteger[101];
        nn[0] = 1;
        nn[1] = 2;
        nn[2] = -8;
        for (int k = 3; k <= 100; k++)
            nn[k] = 111 * nn[k - 1] - 1130 * nn[k - 2] + 3000 * nn[k - 3];
        foreach (int n in new[] { 3, 4, 5, 6, 7, 8, 20, 30, 50, 100 })
            Console.WriteLine($"{n,4} -> {Common.Ratio16(nn[n], nn[n - 1])}");
        Console.WriteLine();
    }
}

static class Task2
{
    const string E = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351";

    // value = m / 10^s, rounded to 500 significant digits, half to even
    static (BigInteger, int) Round500(BigInteger m, int s)
    {
        while (true)
        {
            BigInteger mag = BigInteger.Abs(m);
            int d = mag.ToString().Length;
            if (d <= 500) return (m, s);
            int k = d - 500;
            BigInteger p = Common.Pow10(k);
            BigInteger q = BigInteger.DivRem(mag, p, out BigInteger r);
            int c = (r * 2).CompareTo(p);
            if (c > 0 || (c == 0 && !q.IsEven)) q += 1;
            m = m.Sign < 0 ? -q : q;
            s -= k;
        }
    }

    static string Balance(int years)
    {
        string digits = E.Replace(".", "");
        BigInteger m0 = BigInteger.Parse(digits);
        int s0 = digits.Length - 1;
        var (m, s) = Round500(m0 - Common.Pow10(s0), s0);
        for (int year = 1; year <= years; year++)
        {
            (m, s) = Round500(m * year, s);
            (m, s) = Round500(m - Common.Pow10(s), s);
        }
        return Common.Ratio16(m, Common.Pow10(s));
    }

    public static void ChaoticBankSociety()
    {
        Console.WriteLine("Bank balance after 25 years =  " + Balance(25));
        Console.WriteLine();
        for (int year = 200; year <= 255; year += 5)
            Console.WriteLine($"{year} -> {Balance(year)}");
        Console.WriteLine();
    }
}

static class Task3
{
    public static void SiegfriedRump()
    {
        BigInteger a = 77617, b = 33096;
        BigInteger a2 = a * a, b2 = b * b, b4 = b2 * b2, b6 = b4 * b2, b8 = b4 * b4;
        // 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4
        BigInteger clause1 = b6 * 1335 / 4;
        BigInteger clause2 = a2 * (11 * a2 * b2 - b6 - 121 * b4 - 2);
        BigInteger clause3 = b8 * 11 / 2;
        BigInteger twoB = 2 * b;
        // the three integer clauses plus a / (2b), over the denominator 2b
        BigInteger num = (clause1 + clause2 + clause3) * twoB + a;
        Console.WriteLine("rump(77617, 33096) =  " + Common.Ratio16(num, twoB));
    }
}
