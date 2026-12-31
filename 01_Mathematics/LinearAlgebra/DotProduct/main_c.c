// Rosetta Code: Dot product - https://rosettacode.org/wiki/Dot_product
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Its arrays.h helper library is not available, so the vectors are plain arrays and dot3 is a plain loop.
#include <stdio.h>
#include <stdlib.h>

static long dot3(const long *a, const long *b)
{
    long sum = 0;
    for (int i = 0; i < 3; i++)
        sum += a[i] * b[i];
    return sum;
}

int main(void)
{
    long a[3] = { 1,  3, -5};
    long b[3] = { 4, -2, -1};

    printf("%ld\n", dot3(a, b));

    exit(EXIT_SUCCESS);
}
