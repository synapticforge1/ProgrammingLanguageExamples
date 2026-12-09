// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_py.py.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

int main(void) {
    clock_t start = clock();

    // Pre-allocated buffer; 1,000,000 numbers need 6,888,896 bytes plus the terminator.
    char *output = malloc(8000000);
    char *p = output;
    for (int i = 1; i <= 1000000; i++) {
        p += sprintf(p, "%d ", i);
    }
    *p = '\0';

    double ms = (double)(clock() - start) * 1000.0 / CLOCKS_PER_SEC;
    fprintf(stderr, "%f milli-s\n", ms);

    // The string itself is not printed (about 6.9 MB); a summary read back from it is.
    size_t len = strlen(output);
    long count = 0;
    for (size_t i = 0; i < len; i++) {
        if (output[i] == ' ') count++;
    }
    size_t end = len - 1;            // the trailing space
    size_t first = end;
    while (first > 0 && output[first - 1] != ' ') first--;
    printf("Built a string of %ld numbers: %zu characters\n", count, len);
    printf("Last number: %.*s\n", (int)(end - first), output + first);
    free(output);
    return 0;
}
