// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <stdbool.h>
#include <string.h>

// An element is either an integer or a string (the shared data mixes both).
typedef struct { bool is_str; int n; const char *s; } item;

static item num(int n) { item e = { false, n, NULL }; return e; }
static item str(const char *s) { item e = { true, 0, s }; return e; }

static bool same(item a, item b)
{
    if (a.is_str != b.is_str)
        return false;
    return a.is_str ? strcmp(a.s, b.s) == 0 : a.n == b.n;
}

/* Returns `true' if element `e' is in array `a'. Otherwise, returns `false'.
 * Checks only the first `n' elements. Pure, O(n).
 */
bool elem(item *a, size_t n, item e)
{
    for (size_t i = 0; i < n; ++i)
        if (same(a[i], e))
            return true;

    return false;
}

/* Removes the duplicates in array `a' of given length `n'. Returns the number
 * of unique elements. In-place, order preserving, O(n ^ 2).
 */
size_t nub(item *a, size_t n)
{
    size_t m = 0;

    for (size_t i = 0; i < n; ++i)
        if (!elem(a, m, a[i]))
            a[m++] = a[i];

    return m;
}

/* Out-place version of `nub'. Pure, order preserving, alloc < n * sizeof(item)
 * bytes, O(n ^ 2).
 */
size_t nub_new(item **b, item *a, size_t n)
{
    item *c = malloc(n * sizeof(item));
    memcpy(c, a, n * sizeof(item));
    size_t m = nub(c, n);
    *b = malloc(m * sizeof(item));
    memcpy(*b, c, m * sizeof(item));
    free(c);
    return m;
}

int main(void)
{
    item a[] = { num(1), num(2), num(3), str("a"), str("b"), str("c"),
                 num(2), num(3), num(4), str("b"), str("c"), str("d") };
    item *b;

    size_t n = nub_new(&b, a, sizeof(a) / sizeof(a[0]));

    printf("[");
    for (size_t i = 0; i < n; ++i) {
        if (i > 0)
            printf(", ");
        if (b[i].is_str)
            printf("'%s'", b[i].s);
        else
            printf("%d", b[i].n);
    }
    puts("]");

    free(b);
    return 0;
}
