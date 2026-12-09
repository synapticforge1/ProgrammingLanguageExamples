// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (ParallelCalculations_c.c), adapted to the shared test data and to the zig cc toolchain (POSIX threads instead of OpenMP). See ATTRIBUTION.md.
#include <stdio.h>
#include <math.h>
#include <pthread.h>

#define COUNT 6

typedef unsigned long long u64;

static const u64 numbers[COUNT] = {
    112272537195293ULL, 112582718962171ULL, 112272537095293ULL,
    115280098190773ULL, 115797840077099ULL, 1099726829285419ULL
};
static u64 lowest[COUNT];

static u64 lowest_factor(u64 n, u64 start) {
    if (n % 2 == 0) return 2;
    u64 search_max = (u64)sqrt((double)n) + 1;
    for (u64 i = start; i < search_max; i += 2)
        if (n % i == 0) return i;
    return n;
}

/* One thread per number; each writes only its own slot of lowest[]. */
static void *worker(void *arg) {
    int i = (int)(size_t)arg;
    lowest[i] = lowest_factor(numbers[i], 3);
    return NULL;
}

int main(void) {
    pthread_t threads[COUNT];
    for (int i = 0; i < COUNT; i++)
        pthread_create(&threads[i], NULL, worker, (void *)(size_t)i);
    for (int i = 0; i < COUNT; i++)
        pthread_join(threads[i], NULL);

    printf("For these numbers:\n");
    for (int i = 0; i < COUNT; i++) printf("%llu\n", numbers[i]);

    int best = 0;
    for (int i = 1; i < COUNT; i++)
        if (lowest[i] > lowest[best] || (lowest[i] == lowest[best] && numbers[i] > numbers[best]))
            best = i;

    u64 n = numbers[best], low = lowest[best];
    printf("The one with the largest minimum prime factor is %llu:\n", n);
    printf("All its prime factors in order are: [");
    int first = 1;
    while (n > 1) {
        printf(first ? "%llu" : ", %llu", low);
        first = 0;
        n /= low;
        low = lowest_factor(n, low > 3 ? low : 3);
    }
    printf("]\n");
    return 0;
}
