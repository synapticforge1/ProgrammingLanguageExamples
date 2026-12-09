// Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>  /* for qsort */
#include <string.h>  /* for strlen */
#include <ctype.h>

/* portable case-insensitive compare (strcasecmp is POSIX only) */
static int ci_cmp(const char *a, const char *b)
{
    while (*a && tolower((unsigned char)*a) == tolower((unsigned char)*b)) { a++; b++; }
    return tolower((unsigned char)*a) - tolower((unsigned char)*b);
}

int mycmp(const void *s1, const void *s2)
{
    const char *l = *(const char **)s1, *r = *(const char **)s2;
    size_t ll = strlen(l), lr = strlen(r);

    if (ll > lr) return -1;
    if (ll < lr) return 1;
    return ci_cmp(l, r);
}

int main()
{
    const char *strings[] = {
      "Here", "are", "some", "sample", "strings", "to", "be", "sorted" };
    size_t n = sizeof(strings)/sizeof(*strings);

    qsort(strings, n, sizeof(*strings), mycmp);
    for (size_t i = 0; i < n; i++)
        printf("%s%s", i ? " " : "", strings[i]);
    printf("\n");
    return 0;
}
