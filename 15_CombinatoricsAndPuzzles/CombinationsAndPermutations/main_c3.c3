// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn double perm(double n, double k)
{
    double result = 1.0;
    double i = 0.0;
    while (i < k)
    {
        result *= n - i;
        i += 1.0;
    }
    return result;
}

fn double comb(double n, double k)
{
    return perm(n, k) / perm(k, k);
}

fn void main()
{
    double p = 12.0;
    double c = 60.0;
    double j = 1.0;
    double k = 10.0;
    while (j < p)
    {
        io::printfn("P(%.1f,%.1f) = %d", p, j, (long)perm(p, j));
        j += 1.0;
    }
    while (k < c)
    {
        io::printfn("C(%.1f,%.1f) = %d", c, k, (long)comb(c, k));
        k += 10.0;
    }
}
