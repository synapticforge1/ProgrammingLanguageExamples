// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);
var sb = new StringBuilder();
sb.Append("Calmo numbers under 1,000:\n");
sb.Append("Number  Eligible divisors           Partial sums\n");
sb.Append("------------------------------------------------\n");
const int Limit = 1000;
for (int i = 2; i < Limit; ++i)
{
    var ed = EligibleDivisors(i);
    if (ed.Count == 0 || ed.Count % 3 != 0) continue;
    bool isCalmo = true;
    var ps = new List<int>();
    for (int j = 0; j < ed.Count; j += 3)
    {
        int sum = ed[j] + ed[j + 1] + ed[j + 2];
        if (!IsPrime(sum))
        {
            isCalmo = false;
            break;
        }
        ps.Add(sum);
    }
    if (isCalmo)
        sb.Append(i.ToString().PadLeft(3)).Append("     [").Append(string.Join(", ", ed)).Append("]  \t[").Append(string.Join(", ", ps)).Append("]\n");
}
Console.Out.Write(sb.ToString());

static bool IsPrime(int n)
{
    if (n < 2) return false;
    if (n % 2 == 0) return n == 2;
    if (n % 3 == 0) return n == 3;
    int d = 5;
    while (d * d <= n)
    {
        if (n % d == 0) return false;
        d += 2;
        if (n % d == 0) return false;
        d += 4;
    }
    return true;
}

static List<int> EligibleDivisors(int n)
{
    var divs = new List<int>();
    if (n < 1) return divs;
    int k = n % 2 != 0 ? 2 : 1;
    for (int i = k + 1; i * i <= n; i += k)
    {
        if (n % i == 0)
        {
            divs.Add(i);
            int j = n / i;
            if (j != i) divs.Add(j);
        }
    }
    if (divs.Count > 1) divs.Sort();
    return divs;
}
