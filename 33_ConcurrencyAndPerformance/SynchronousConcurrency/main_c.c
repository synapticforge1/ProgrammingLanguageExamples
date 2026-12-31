// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for this toolchain (libco is not available, so the cothreads are pthreads). See ATTRIBUTION.md.
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* One shared line slot, handed over under a mutex, like the cothread switch in the RC version. */
static pthread_mutex_t mtx = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t cv = PTHREAD_COND_INITIALIZER;
static char line[4096];
static int has_line = 0;  /* the slot holds a line for the printer */
static int done = 0;      /* the reader has sent every line */
static int count_ready = 0;
static size_t count = 0;  /* number of lines printed */

/* The printer thread prints every line from the reader and counts them. */
static void *printer_entry(void *arg) {
    (void)arg;
    pthread_mutex_lock(&mtx);
    for (;;) {
        while (!has_line && !done) pthread_cond_wait(&cv, &mtx);
        if (has_line) {
            fputs(line, stdout);
            count++;
            has_line = 0;
            pthread_cond_broadcast(&cv);
        } else break;
    }
    count_ready = 1;  /* send the count back to the reader */
    pthread_cond_broadcast(&cv);
    pthread_mutex_unlock(&mtx);
    return NULL;
}

int main(void) {
    pthread_t printer;
    pthread_create(&printer, NULL, printer_entry, NULL);

    /* The reader (main thread) reads every line of the file and passes it on. */
    FILE *input = fopen("rsc/input.txt", "r");
    if (input == NULL) { perror("fopen"); return 1; }
    char buf[4096];
    while (fgets(buf, sizeof buf, input) != NULL) {
        pthread_mutex_lock(&mtx);
        while (has_line) pthread_cond_wait(&cv, &mtx);
        strcpy(line, buf);
        has_line = 1;
        pthread_cond_broadcast(&cv);
        pthread_mutex_unlock(&mtx);
    }
    fclose(input);

    pthread_mutex_lock(&mtx);
    while (has_line) pthread_cond_wait(&cv, &mtx);
    done = 1;
    pthread_cond_broadcast(&cv);
    while (!count_ready) pthread_cond_wait(&cv, &mtx);
    size_t n = count;
    pthread_mutex_unlock(&mtx);

    printf("Printed %zu lines.\n", n);
    pthread_join(printer, NULL);
    return 0;
}
