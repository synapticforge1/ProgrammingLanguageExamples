// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_py.py.
// Changed (D29): timings to stderr; shared minstd data and a sorted/sum check on stdout.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or the C library qsort otherwise.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

static int cmp_int(const void *a, const void *b) {
    int x = *(const int *)a, y = *(const int *)b;
    return (x > y) - (x < y);
}
static void builtin_sort(int *a, int n) { qsort(a, (size_t)n, sizeof(int), cmp_int); }

static void radix_sort(int *a, int n, int mx) {
    int *tmp = malloc((size_t)n * sizeof(int));
    int *src = a, *dst = tmp;
    for (int shift = 0; shift < 32 && (mx >> shift) > 0; shift += 8) {
        size_t cnt[257];
        memset(cnt, 0, sizeof cnt);
        for (int i = 0; i < n; i++) cnt[((src[i] >> shift) & 255) + 1]++;
        for (int i = 0; i < 256; i++) cnt[i + 1] += cnt[i];
        for (int i = 0; i < n; i++) dst[cnt[(src[i] >> shift) & 255]++] = src[i];
        int *t = src; src = dst; dst = t;
    }
    if (src != a) memcpy(a, src, (size_t)n * sizeof(int));
    free(tmp);
}

static void engine_sort(int *a, int n) {
    int is_sorted = 1, is_rev = 1, mn = a[0], mx = a[0];
    for (int i = 1; i < n; i++) {
        if (a[i] < a[i - 1]) is_sorted = 0;
        if (a[i] > a[i - 1]) is_rev = 0;
        if (a[i] < mn) mn = a[i];
        if (a[i] > mx) mx = a[i];
    }
    if (is_sorted) return;
    if (is_rev) {
        for (int i = 0, j = n - 1; i < j; i++, j--) { int t = a[i]; a[i] = a[j]; a[j] = t; }
        return;
    }
    if ((long long)mx - mn < (long long)n * 5 && mn >= 0) radix_sort(a, n, mx);
    else builtin_sort(a, n);
}

static void hybrid_sort(int *a, int n) {
    if (n < 10000) { builtin_sort(a, n); return; }
    int f = a[0], m = a[n / 2], l = a[n - 1];
    int structured = (f <= m && m <= l) || (f >= m && m >= l);
    if (structured) builtin_sort(a, n);
    else engine_sort(a, n);
}

// Park-Miller "minstd": state starts at 1 for each size.
static unsigned long long seed;
static unsigned minstd(void) {
    seed = seed * 48271ULL % 2147483647ULL;
    return (unsigned)seed;
}

static void make_data(int scene, int size, int *d) {
    seed = 1;
    for (int i = 0; i < size; i++) {
        if (scene == 0) d[i] = 1;
        else if (scene == 1) d[i] = i;
        else if (scene == 2) d[i] = (int)(minstd() % (unsigned)(size + 1));
        else d[i] = size - i;
    }
}

static double now(void) {
    struct timespec ts;
    timespec_get(&ts, TIME_UTC);
    return (double)ts.tv_sec + (double)ts.tv_nsec * 1e-9;
}

int main(void) {
    int sizes[] = {1000, 10000, 100000, 1000000};
    const char *scenes[] = {"ones", "ascending", "random", "descending"};
    const char *names[] = {"qsort_builtin", "RADIX_ENGINE", "C_HYBRID"};
    fprintf(stderr, "%-20s", "Algorithm");
    for (int s = 0; s < 4; s++) fprintf(stderr, " %-10d", sizes[s]);
    fprintf(stderr, "\n");
    int *d = malloc(1000000 * sizeof(int));
    int *first[4];  // the first algorithm's result for each size
    for (int s = 0; s < 4; s++) first[s] = malloc((size_t)sizes[s] * sizeof(int));
    for (int sc = 0; sc < 4; sc++) {
        fprintf(stderr, "\n--- Data: %s ---\n", scenes[sc]);
        int agree[4] = {1, 1, 1, 1};  // every result so far sorted and equal to the first
        for (int al = 0; al < 3; al++) {
            fprintf(stderr, "%-20s", names[al]);
            for (int s = 0; s < 4; s++) {
                int n = sizes[s];
                make_data(sc, n, d);
                long long sum = 0;
                for (int i = 0; i < n; i++) sum += d[i];
                double t0 = now();
                if (al == 0) builtin_sort(d, n);
                else if (al == 1) engine_sort(d, n);
                else hybrid_sort(d, n);
                double t1 = now();
                long long sum2 = 0;
                for (int i = 0; i < n; i++) { sum2 += d[i]; if (i > 0 && d[i] < d[i - 1]) agree[s] = 0; }
                if (sum != sum2) agree[s] = 0;
                if (al == 0) memcpy(first[s], d, (size_t)n * sizeof(int));
                else if (memcmp(first[s], d, (size_t)n * sizeof(int)) != 0) agree[s] = 0;
                fprintf(stderr, "%-11.4f", t1 - t0);
            }
            fprintf(stderr, "\n");
        }
        for (int s = 0; s < 4; s++) {
            int n = sizes[s];
            if (!agree[s]) { printf("MISMATCH in %s %d\n", scenes[sc], n); return 1; }
            long long sum = 0;
            for (int i = 0; i < n; i++) sum += first[s][i];
            printf("%-10s %7d: sorted, sum %lld, min %d, max %d\n", scenes[sc], n, sum, first[s][0], first[s][n - 1]);
        }
    }
    free(d);
    for (int s = 0; s < 4; s++) free(first[s]);
    printf("All sorts agree.\n");
    return 0;
}
