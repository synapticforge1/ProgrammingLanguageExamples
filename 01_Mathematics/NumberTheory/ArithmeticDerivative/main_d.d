// Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;

ulong[] primeFactors(ulong n) {
    ulong[] factors;
    if (n < 2) return factors;
    immutable ulong[8] inc = [4, 2, 4, 2, 4, 6, 2, 6];
    while (n % 2 == 0) {
        factors ~= 2;
        n /= 2;
    }
    while (n % 3 == 0) {
        factors ~= 3;
        n /= 3;
    }
    while (n % 5 == 0) {
        factors ~= 5;
        n /= 5;
    }
    ulong k = 7;
    size_t i = 0;
    while (k * k <= n) {
        if (n % k == 0) {
            factors ~= k;
            n /= k;
        } else {
            k += inc[i];
            i = (i + 1) % 8;
        }
    }
    if (n > 1) factors ~= n;
    return factors;
}

double D(double n) {
    if (n < 0) return -D(-n);
    if (n < 2) return 0;
    ulong[] factors;
    if (n < 1e19) {
        factors = primeFactors(cast(ulong) n);
    } else {
        ulong g = cast(ulong)(n / 100);
        factors = primeFactors(g);
        factors ~= [2, 2, 5, 5];
    }
    immutable length = factors.length;
    if (length == 1) return 1;
    if (length == 2) return cast(double)(factors[0] + factors[1]);
    immutable double first = cast(double) factors[0];
    immutable double d = n / first;
    return D(d) * first + d;
}

void main() {
    long[200] ad;
    foreach (n; -99 .. 101) {
        ad[n + 99] = cast(long) D(cast(double) n);
    }
    foreach (n; 0 .. 200) {
        writef("%4d ", ad[n]);
        if ((n + 1) % 10 == 0) writeln();
    }
    writeln();
    double pow = 1;
    foreach (m; 1 .. 21) {
        pow *= 10;
        writefln("D(10^%2d) / 7 = %.0f", m, D(pow) / 7);
    }
}
