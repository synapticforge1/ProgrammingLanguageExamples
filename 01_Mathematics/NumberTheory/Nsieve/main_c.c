// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>

static void nsieve(int n) {
    int count = 0;
    unsigned char *flags = calloc(n, 1);
    for (int i = 2; i < n; i++) {
        if (!flags[i]) {
            count++;
            for (int j = i << 1; j < n; j += i) flags[j] = 1;
        }
    }
    free(flags);
    printf("Primes up to %8d %8d\n", n, count);
}

int main(int argc, char **argv) {
    int n = argc > 1 ? atoi(argv[1]) : 4;
    for (int i = 0; i < 3; i++) nsieve(10000 << (n - i));
    return 0;
}
