// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the RC code used doubles (17 digits); the shared output has 50 decimals, so the fraction is held exactly as P/Q
// (the backward loop temp = b / (a + temp) becomes P, Q = b*Q, a*Q + P with std.bigint) and the 50 digits come from one long division, rounded half to even.
import std.stdio;
import std.bigint;
import std.conv : to;
import std.typecons : Tuple, tuple;
import std.array : replicate;

string calc(Tuple!(int, int) function(int) f, int n) {
    BigInt p = 0, q = 1;
    foreach_reverse (ni; 1 .. n + 1) {
        auto c = f(ni);
        BigInt np = BigInt(c[1]) * q;
        q = BigInt(c[0]) * q + p;
        p = np;
    }
    BigInt r = BigInt(f(0)[0]) * q + p;
    BigInt num = r * BigInt(10) ^^ 50;
    BigInt quo = num / q;
    BigInt rem = num - quo * q;
    auto cmp = (rem * 2).opCmp(q);
    if (cmp > 0 || (cmp == 0 && (quo % 2) != 0)) quo += 1;
    string s = quo.toDecimalString();
    if (s.length < 51) s = replicate("0", 51 - s.length) ~ s;
    return s[0 .. $ - 50] ~ "." ~ s[$ - 50 .. $];
}

Tuple!(int, int) sqrt2(int n) { return n > 0 ? tuple(2, 1) : tuple(1, 1); }
Tuple!(int, int) napier(int n) { return tuple(n > 0 ? n : 2, n > 1 ? n - 1 : 1); }
Tuple!(int, int) pi(int n) { return tuple(n > 0 ? 6 : 3, (2 * n - 1) * (2 * n - 1)); }

void main() {
    writeln("sqrt(2) ~ ", calc(&sqrt2, 200));
    writeln("e       ~ ", calc(&napier, 200));
    writeln("pi      ~ ", calc(&pi, 200));
}
