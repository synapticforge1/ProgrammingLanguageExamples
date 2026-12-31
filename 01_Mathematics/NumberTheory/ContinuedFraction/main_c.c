// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the RC code used double (17 digits); the shared output has 50 decimals, so the fraction is held exactly as P/Q in a small
// big-number type (128 limbs of 9 decimal digits): the RC backward loop temp = b / (a + temp) becomes P, Q = b*Q, a*Q + P, and the
// 50 digits come from long division by repeated subtraction, rounded half to even.
#include <stdio.h>
#include <string.h>

#define N 128
#define BASE 1000000000LL

typedef struct { long long d[N]; } Big;
typedef struct { long long a, b; } Frac;

static Big from_int(long long v) { Big r; memset(&r, 0, sizeof r); r.d[0] = v; return r; }

static Big mul_small(const Big *x, long long k) {
    Big r; long long c = 0;
    for (int i = 0; i < N; i++) { long long v = x->d[i] * k + c; r.d[i] = v % BASE; c = v / BASE; }
    return r;
}

static Big add(const Big *x, const Big *y) {
    Big r; long long c = 0;
    for (int i = 0; i < N; i++) { long long v = x->d[i] + y->d[i] + c; r.d[i] = v % BASE; c = v / BASE; }
    return r;
}

static int cmp(const Big *x, const Big *y) {
    for (int i = N - 1; i >= 0; i--) if (x->d[i] != y->d[i]) return x->d[i] < y->d[i] ? -1 : 1;
    return 0;
}

static void sub(Big *x, const Big *y) {
    long long borrow = 0;
    for (int i = 0; i < N; i++) {
        long long v = x->d[i] - y->d[i] - borrow;
        if (v < 0) { v += BASE; borrow = 1; } else borrow = 0;
        x->d[i] = v;
    }
}

static Frac fsqrt2(int n) { Frac f = { n > 0 ? 2 : 1, 1 }; return f; }
static Frac fnapier(int n) { Frac f = { n > 0 ? n : 2, n > 1 ? n - 1 : 1 }; return f; }
static Frac fpi(int n) { Frac f = { n > 0 ? 6 : 3, (long long)(2 * n - 1) * (2 * n - 1) }; return f; }

static void calc(const char *name, Frac (*fun)(int), int n) {
    Big p = from_int(0), q = from_int(1);
    for (int ni = n; ni > 0; ni--) {
        Frac f = fun(ni);
        Big np = mul_small(&q, f.b);
        Big aq = mul_small(&q, f.a);
        q = add(&aq, &p);
        p = np;
    }
    Frac first = fun(0);
    Big aq = mul_small(&q, first.a);
    Big r = add(&aq, &p);
    int digits[51];
    for (int k = 0; k < 51; k++) {
        if (k > 0) r = mul_small(&r, 10);
        int dg = 0;
        while (cmp(&r, &q) >= 0) { sub(&r, &q); dg++; }
        digits[k] = dg;
    }
    Big twice = mul_small(&r, 2);
    int c = cmp(&twice, &q);
    if (c > 0 || (c == 0 && (digits[50] & 1))) {
        for (int k = 50; k >= 0; k--) {
            if (++digits[k] < 10) break;
            digits[k] = 0;
        }
    }
    printf("%s%d.", name, digits[0]);
    for (int k = 1; k < 51; k++) putchar('0' + digits[k]);
    putchar('\n');
}

int main(void) {
    calc("sqrt(2) ~ ", fsqrt2, 200);
    calc("e       ~ ", fnapier, 200);
    calc("pi      ~ ", fpi, 200);
    return 0;
}
