// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// RC's O(N^2) loop (cc = a*a + b*b - coeff*a*b, c = (int)(sqrt(cc) + 0.5)) now also keeps each triple, sorted, and prints
// the list as main_py.py does; the extra credit counts the 60 degree triples whose sides are not all equal.
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

typedef struct { int a, b, c; } Triple;

static int coeff[3] = { 0, 1, -1 };
static int angles[3] = { 90, 60, 120 };

static int cmp(const void *p, const void *q)
{
    const Triple *x = p, *y = q;
    if (x->a != y->a) return x->a - y->a;
    if (x->b != y->b) return x->b - y->b;
    return x->c - y->c;
}

// Finds the triples for coefficient k; stores them (sorted) in out when it is not NULL; skip_same drops (n, n, n).
static int solve(int max, int k, Triple *out, int skip_same)
{
    int counter = 0;
    for (int a = 1; a <= max; a++)
        for (int b = 1; b <= a; b++)
        {
            int cc = a * a + b * b - coeff[k] * a * b;
            int c = (int)(sqrt(cc) + 0.5);
            if (c <= max && c * c == cc)
            {
                if (skip_same && a == b && b == c) continue;
                if (out)
                {
                    int t[3] = { a, b, c };
                    for (int i = 0; i < 3; i++)
                        for (int j = i + 1; j < 3; j++)
                            if (t[j] < t[i]) { int s = t[i]; t[i] = t[j]; t[j] = s; }
                    out[counter].a = t[0]; out[counter].b = t[1]; out[counter].c = t[2];
                }
                counter++;
            }
        }
    return counter;
}

int main(void)
{
    int n = 13;
    Triple found[64];
    printf("Integer triangular triples for sides 1..%d:\n", n);
    for (int k = 0; k < 3; k++)
    {
        int count = solve(n, k, found, 0);
        qsort(found, count, sizeof(Triple), cmp);
        printf("  %3d degrees has %d solutions:\n    [", angles[k], count);
        for (int i = 0; i < count; i++)
            printf("%s(%d, %d, %d)", i ? ", " : "", found[i].a, found[i].b, found[i].c);
        printf("]\n");
    }
    printf("Extra credit: %d\n", solve(10000, 1, NULL, 1));
    return 0;
}
