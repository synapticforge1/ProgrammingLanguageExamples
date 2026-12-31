// Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// std::math::bigint does the big-number work; its mod_pow crashes in 0.8.7 (barrett_reduction), so powmod below is square-and-multiply with %.
import std::io, std::math::bigint;

fn BigInt powmod(BigInt base, BigInt exp, BigInt mod)
{
    BigInt result = bigint::from_int(1);
    BigInt zero = bigint::from_int(0);
    base = base % mod;
    while (exp != zero)
    {
        if (exp.is_odd()) result = (result * base) % mod;
        base = (base * base) % mod;
        exp = exp >> 1;
    }
    return result;
}

fn BigInt legendre(BigInt a, BigInt p)
{
    return powmod(a, (p - bigint::from_int(1)) / bigint::from_int(2), p);
}

// the square root of n mod p; ok is false when n is not a square
fn BigInt tonelli(BigInt n, BigInt p, bool* ok)
{
    BigInt one = bigint::from_int(1);
    BigInt two = bigint::from_int(2);
    *ok = true;
    if (legendre(n, p) != one)
    {
        *ok = false;
        return bigint::from_int(0);
    }
    BigInt q = p - one;
    int s = 0;
    while (!q.is_odd())
    {
        q = q >> 1;
        s++;
    }
    if (s == 1) return powmod(n, (p + one) / bigint::from_int(4), p);
    BigInt z = two;
    while (legendre(z, p) != p - one) z = z + one;
    BigInt c = powmod(z, q, p);
    BigInt r = powmod(n, (q + one) / two, p);
    BigInt t = powmod(n, q, p);
    int m = s;
    while (t != one)
    {
        BigInt t2 = (t * t) % p;
        int i = 1;
        while (i < m && t2 != one)
        {
            t2 = (t2 * t2) % p;
            i++;
        }
        BigInt b = c;
        for (int k = 0; k < m - i - 1; k++) b = (b * b) % p;
        r = (r * b) % p;
        c = (b * b) % p;
        t = (t * c) % p;
        m = i;
    }
    return r;
}

fn void show(String ns, String ps)
{
    BigInt n;
    BigInt p;
    n.init_string_radix(ns, 10)!!;
    p.init_string_radix(ps, 10)!!;
    bool ok;
    BigInt r = tonelli(n, p, &ok);
    io::printfn("n = %s p = %s", ns, ps);
    if (!ok)
    {
        io::printn("\t  no solution exists");
        return;
    }
    io::printfn("\t  roots : %s %s", r.to_string(tmem), (p - r).to_string(tmem));
}

fn void main()
{
    show("10", "13");
    show("56", "101");
    show("1030", "10009");
    show("44402", "100049");
    show("665820697", "1000000009");
    show("881398088036", "1000000000039");
    show("41660815127637347468140745042827704103445750172002", "100000000000000000000000000000000000000000000000577");
}
