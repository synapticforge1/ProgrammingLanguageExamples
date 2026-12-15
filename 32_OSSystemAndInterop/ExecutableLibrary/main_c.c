// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for the shared test data and the single-file form (D42). See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
#include <stdio.h>
#include <stdlib.h>

/* ---- the library (RC's hailstone.c) ---- */

long hailstone(long n, long **seq)
{
    long len = 0, buf_len = 4;
    if (seq)
        *seq = malloc(sizeof(long) * buf_len);

    while (1) {
        if (seq) {
            if (len >= buf_len) {
                buf_len *= 2;
                *seq = realloc(*seq, sizeof(long) * buf_len);
            }
            (*seq)[len] = n;
        }
        len++;
        if (n == 1) break;
        if (n & 1) n = 3 * n + 1;
        else n >>= 1;
    }
    return len;
}

void free_sequence(long *s) { free(s); }

/* The library's own demo (RC's hail_main, run when the library is executed). */
void hail_main(void)
{
    long *seq;
    long len = hailstone(27, &seq);
    printf("hailstone(27) has %ld elements, starts with [%ld, %ld, %ld, %ld] and ends with [%ld, %ld, %ld, %ld].\n",
           len, seq[0], seq[1], seq[2], seq[3], seq[len - 4], seq[len - 3], seq[len - 2], seq[len - 1]);
    free_sequence(seq);

    long longest = 0, longest_i = 0;
    for (long i = 1; i < 100000; i++) {
        len = hailstone(i, 0);
        if (len > longest) {
            longest_i = i;
            longest = len;
        }
    }
    printf("Maximum length %ld was found for hailstone(%ld) for numbers <100,000\n", longest, longest_i);
}

/* ---- the client (RC's main program using the library) ---- */

int main(void)
{
    hail_main();

    static long freq[1000];
    long upto = 100000, best_len = 0, best = 0;
    for (long i = 1; i < upto; i++)
        freq[hailstone(i, 0)]++;
    for (long k = 0; k < 1000; k++)
        if (freq[k] > best) { best = freq[k]; best_len = k; }

    printf("The length of hailstone sequence that is most common for\n"
           "hailstone(n) where 1<=n<%ld, is %ld. It occurs %ld times.\n", upto, best_len, best);
    return 0;
}
