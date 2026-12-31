// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int LIMIT = 1000;

fn bool is_prime(int n)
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

fn int eligible_divisors(int n, int[] divs)
{
    if (n < 1) return 0;
    int c = 0;
    int k = (n % 2 != 0) ? 2 : 1;
    for (int i = k + 1; i * i <= n; i += k)
    {
        if (n % i == 0)
        {
            divs[c++] = i;
            int j = n / i;
            if (j != i) divs[c++] = j;
        }
    }
    // insertion sort
    for (int a = 1; a < c; a++)
    {
        int v = divs[a];
        int b = a - 1;
        while (b >= 0 && divs[b] > v)
        {
            divs[b + 1] = divs[b];
            b--;
        }
        divs[b + 1] = v;
    }
    return c;
}

fn void print_list(int[] values, int count)
{
    for (int i = 0; i < count; i++)
    {
        if (i > 0) io::print(", ");
        io::printf("%d", values[i]);
    }
}

fn void main()
{
    io::printn("Calmo numbers under 1,000:");
    io::printn("Number  Eligible divisors           Partial sums");
    io::printn("------------------------------------------------");
    int[64] ed;
    int[32] ps;
    for (int i = 2; i < LIMIT; ++i)
    {
        int edc = eligible_divisors(i, &ed);
        if (edc == 0 || edc % 3 != 0) continue;
        bool is_calmo = true;
        int psc = 0;
        for (int j = 0; j < edc; j += 3)
        {
            int sum = ed[j] + ed[j + 1] + ed[j + 2];
            if (!is_prime(sum))
            {
                is_calmo = false;
                break;
            }
            ps[psc++] = sum;
        }
        if (is_calmo)
        {
            io::printf("%3d     [", i);
            print_list(&ed, edc);
            io::print("]  \t[");
            print_list(&ps, psc);
            io::printn("]");
        }
    }
}
