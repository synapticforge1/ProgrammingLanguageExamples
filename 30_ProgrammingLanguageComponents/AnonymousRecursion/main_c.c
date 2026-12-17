// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Clang (zig cc) has no nested functions, which the RC code uses (GNU C), so the helper is a file-scope static function.
#include <stdio.h>

static long fib_i(long n) { return n < 2 ? n : fib_i(n - 2) + fib_i(n - 1); }

// Returns 0 and no value for a negative argument.
static int fib(long x, long *out)
{
    if (x < 0) return 0;
    *out = fib_i(x);
    return 1;
}

int main(void)
{
    long ns[] = {-1, 0, 1, 2, 3, 4, 5, 10};
    for (int i = 0; i < 8; i++) {
        long r;
        if (fib(ns[i], &r)) printf("Fib(%ld) = %ld\n", ns[i], r);
        else printf("Fib(%ld) = None\n", ns[i]);
    }
    return 0;
}
