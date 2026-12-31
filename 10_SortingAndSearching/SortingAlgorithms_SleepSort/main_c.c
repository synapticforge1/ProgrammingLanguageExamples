// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Adapted from the Rosetta Code C solution (GFDL 1.3): fork() does not exist on Windows, so each value gets a pthread instead of a forked process. See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, nanosleep is hidden without this */
#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <time.h>

/* RC: sleep(atoi(v[c])); printf("%d\n", c);  here: sleep value*50 ms, print "value " */
static void *worker(void *arg)
{
    int c = *(int *)arg;
    struct timespec ts = { c * 50 / 1000, (long)(c * 50 % 1000) * 1000000L };
    nanosleep(&ts, NULL);
    printf("%d ", c);
    fflush(stdout);
    return NULL;
}

int main(void)
{
    int v[] = {3, 1, 4, 1, 5, 9, 2, 6};
    int n = sizeof v / sizeof v[0];
    pthread_t t[8];

    for (int i = 0; i < n; i++) printf("%d%s", v[i], i == n - 1 ? "\n" : " ");
    fflush(stdout);
    for (int i = 0; i < n; i++) pthread_create(&t[i], NULL, worker, &v[i]);
    for (int i = 0; i < n; i++) pthread_join(t[i], NULL);
    printf("\n");
    return 0;
}
