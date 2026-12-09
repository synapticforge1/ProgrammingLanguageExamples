// Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <limits.h>
#include <stdlib.h>

// Get size of statically allocated array
#define ARR_LEN(ARR) (sizeof ARR / sizeof *ARR)

static void swap(unsigned *a, unsigned *b) {
    unsigned tmp = *a;
    *a = *b;
    *b = tmp;
}

/* sort unsigned ints */
static void rad_sort_u(unsigned *from, unsigned *to, unsigned bit)
{
   if (!bit || to < from + 1) return;

   unsigned *ll = from, *rr = to - 1;
   for (;;) {
      /* find left most with bit, and right most without bit, swap */
      while (ll < rr && !(*ll & bit)) ll++;
      while (ll < rr &&  (*rr & bit)) rr--;
      if (ll >= rr) break;
      swap(ll, rr);
   }

   if (!(bit & *ll) && ll < to) ll++;
   bit >>= 1;

   rad_sort_u(from, ll, bit);
   rad_sort_u(ll, to, bit);
}

/* sort signed ints: flip highest bit, sort as unsigned, flip back */
static void radix_sort(int *a, const size_t len)
{
   size_t i;
   unsigned *x = (unsigned*) a;

   for (i = 0; i < len; i++) 
            x[i] ^= INT_MIN;

        rad_sort_u(x, x + len, INT_MIN);

        for (i = 0; i < len; i++) 
            x[i] ^= INT_MIN;
}

int main(void)
{
    int x[] = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};

    for (size_t i = 0; i < ARR_LEN(x); i++) 
        printf("%d%c", x[i], i + 1 < ARR_LEN(x) ? ' ' : '\n');

    radix_sort(x, ARR_LEN(x));

    for (size_t i = 0; i < ARR_LEN(x); i++) 
        printf("%d%c", x[i], i + 1 < ARR_LEN(x) ? ' ' : '\n');
}
