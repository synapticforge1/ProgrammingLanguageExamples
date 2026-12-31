// Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// writes the prime factors of n (ascending, with repeats) into f and returns how many
int prime_factors (uint64 n0, uint64[] f) {
    uint64 n = n0;
    int count = 0;
    if (n < 2) {
        return 0;
    }
    uint64[] inc = { 4, 2, 4, 2, 4, 6, 2, 6 };
    while (n % 2 == 0) {
        f[count++] = 2;
        n /= 2;
    }
    while (n % 3 == 0) {
        f[count++] = 3;
        n /= 3;
    }
    while (n % 5 == 0) {
        f[count++] = 5;
        n /= 5;
    }
    uint64 k = 7;
    int i = 0;
    while (k * k <= n) {
        if (n % k == 0) {
            f[count++] = k;
            n /= k;
        } else {
            k += inc[i];
            i = (i + 1) % 8;
        }
    }
    if (n > 1) {
        f[count++] = n;
    }
    return count;
}

double D (double n) {
    if (n < 0) {
        return -D (-n);
    }
    if (n < 2) {
        return 0;
    }
    uint64[] f = new uint64[80];
    int length = 0;
    if (n < 1e19) {
        length = prime_factors ((uint64) n, f);
    } else {
        uint64 g = (uint64) (n / 100);
        length = prime_factors (g, f);
        f[length] = 2;
        f[length + 1] = 2;
        f[length + 2] = 5;
        f[length + 3] = 5;
        length += 4;
    }
    if (length == 1) {
        return 1;
    }
    if (length == 2) {
        return (double) (f[0] + f[1]);
    }
    double first = (double) f[0];
    double d = n / first;
    return D (d) * first + d;
}

void main () {
    int64[] ad = new int64[200];
    for (int n = -99; n <= 100; n++) {
        ad[n + 99] = (int64) D ((double) n);
    }
    for (int n = 0; n < 200; n++) {
        print ("%4lld ", ad[n]);
        if ((n + 1) % 10 == 0) {
            print ("\n");
        }
    }
    print ("\n");
    double pow = 1;
    for (int m = 1; m <= 20; m++) {
        pow *= 10;
        print ("D(10^%2d) / 7 = %.0f\n", m, D (pow) / 7);
    }
}
