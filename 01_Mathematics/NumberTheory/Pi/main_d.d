// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (the first 1000 digits, 40 per line, no decimal point). See ATTRIBUTION.md.
import std.stdio, std.bigint;

void main() {
    int ndigits = 0;
    auto q = BigInt(1);
    auto r = BigInt(0);
    auto t = q;
    auto k = q;
    auto n = BigInt(3);
    auto l = n;

    while (ndigits < 1_000) {
        if (4 * q + r - t < n * t) {
            write(n); ndigits++;
            if (ndigits % 40 == 0) writeln();
            auto nr = 10 * (r - n * t);
            n = ((10 * (3 * q + r)) / t) - 10 * n;
            q *= 10;
            r = nr;
        } else {
            auto nr = (2    * q + r) * l;
            auto nn = (q * (7 * k + 2) + r * l) / (t * l);
            q *= k;
            t *= l;
            l += 2;
            k++;
            n = nn;
            r = nr;
        }
    }
}
