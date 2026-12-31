// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.algorithm : sort, map;
import std.array : array, join;
import std.conv : to;
import std.format : format;

enum LIMIT = 1000;

bool isPrime(int n)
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

int[] eligibleDivisors(int n)
{
    int[] divs;
    if (n < 1) return divs;
    int k = (n % 2 != 0) ? 2 : 1;
    for (int i = k + 1; i * i <= n; i += k)
    {
        if (n % i == 0)
        {
            divs ~= i;
            int j = n / i;
            if (j != i) divs ~= j;
        }
    }
    if (divs.length > 1) divs.sort();
    return divs;
}

string joinInts(int[] values)
{
    return values.map!(v => v.to!string).array.join(", ");
}

void main()
{
    writeln("Calmo numbers under 1,000:");
    writeln("Number  Eligible divisors           Partial sums");
    writeln("------------------------------------------------");
    foreach (i; 2 .. LIMIT)
    {
        int[] ed = eligibleDivisors(i);
        if (ed.length == 0 || ed.length % 3 != 0) continue;
        bool isCalmo = true;
        int[] ps;
        for (size_t j = 0; j < ed.length; j += 3)
        {
            int sum = ed[j] + ed[j + 1] + ed[j + 2];
            if (!isPrime(sum))
            {
                isCalmo = false;
                break;
            }
            ps ~= sum;
        }
        if (isCalmo)
            writeln(format("%3d     [%s]  \t[%s]", i, joinInts(ed), joinInts(ps)));
    }
}
