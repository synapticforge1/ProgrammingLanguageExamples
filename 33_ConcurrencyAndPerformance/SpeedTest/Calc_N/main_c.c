// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_rs.rs.
#include <pthread.h>
#include <stdatomic.h>
#include <stdint.h>
#include <stdio.h>
#include <time.h>
#ifdef _WIN32
#include <windows.h>
#else
#include <unistd.h>
#endif

typedef int64_t i64;

static i64 partial(i64 n, i64 a1) {
    i64 acc = 0, r1 = n - a1;
    for (i64 a2 = a1; a2 <= r1 / 7; a2++) {
        i64 r2 = r1 - a2, x2 = a1 ^ a2;
        for (i64 a3 = a2; a3 <= r2 / 6; a3++) {
            i64 r3 = r2 - a3, x3 = x2 ^ a3;
            for (i64 a4 = a3; a4 <= r3 / 5; a4++) {
                i64 r4 = r3 - a4, x4 = x3 ^ a4;
                for (i64 a5 = a4; a5 <= r4 / 4; a5++) {
                    i64 r5 = r4 - a5, x5 = x4 ^ a5;
                    for (i64 a6 = a5; a6 <= r5 / 3; a6++) {
                        i64 r6 = r5 - a6, x6 = x5 ^ a6;
                        for (i64 a7 = a6; a7 <= r6 / 2; a7++) {
                            i64 a8 = r6 - a7;
                            acc += x6 ^ a7 ^ a8;
                        }
                    }
                }
            }
        }
    }
    return acc;
}

typedef struct { i64 n, max_a1, total; } Job;
static atomic_llong next_a1;
static atomic_llong total_ans;

static void *run(void *arg) {
    Job *job = arg;
    i64 sum = 0;
    for (;;) {
        i64 a1 = atomic_fetch_add(&next_a1, 1);
        if (a1 > job->max_a1) break;
        sum += partial(job->n, a1);
    }
    atomic_fetch_add(&total_ans, sum);
    return NULL;
}

static int cpu_count(void) {
#ifdef _WIN32
    SYSTEM_INFO si;
    GetSystemInfo(&si);
    return (int)si.dwNumberOfProcessors;
#else
    return (int)sysconf(_SC_NPROCESSORS_ONLN);
#endif
}

static double now(void) {
    struct timespec ts;
    timespec_get(&ts, TIME_UTC);
    return ts.tv_sec + ts.tv_nsec / 1e9;
}

static void calc_n(i64 n) {
    double t1 = now();
    Job job = { n, n / 8, 0 };
    atomic_store(&next_a1, 1);
    atomic_store(&total_ans, 0);
    pthread_t th[256];
    int nt = cpu_count();
    if (nt < 1) nt = 1;
    if (nt > 256) nt = 256;
    for (int i = 0; i < nt; i++) pthread_create(&th[i], NULL, run, &job);
    for (int i = 0; i < nt; i++) pthread_join(th[i], NULL);
    printf("n = %lld, ans = %lld\n", (long long)n, (long long)atomic_load(&total_ans));
    fflush(stdout);
    fprintf(stderr, "n = %lld, cost = %.6fs\n", (long long)n, now() - t1);
}

int main(void) {
    i64 test_values[] = {100, 160, 300, 400, 500, 600};
    for (int i = 0; i < 6; i++) calc_n(test_values[i]);
    return 0;
}
