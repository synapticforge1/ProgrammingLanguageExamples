// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>

#define LEN(a) ((int64_t)(sizeof(a) / sizeof((a)[0])))

static int64_t binary_search(const int64_t *lys, int64_t n, int64_t val) {
    int64_t first = 0;
    int64_t last = n - 1;
    int64_t index = -1;
    while (first <= last && index == -1) {
        int64_t mid = (first + last) / 2;
        if (lys[mid] == val) {
            index = mid;
        } else if (val < lys[mid]) {
            last = mid - 1;
        } else {
            first = mid + 1;
        }
    }
    return index;
}

static int64_t exponential_search(const int64_t *lys, int64_t n, int64_t val) {
    if (lys[0] == val) return 0;
    int64_t index = 1;
    while (index < n && lys[index] <= val) index *= 2;
    return binary_search(lys, index < n ? index : n, val);
}

static void show(const int64_t *lys, int64_t n, int64_t val) {
    int64_t index = exponential_search(lys, n, val);
    if (index >= 0) printf("%" PRId64 ": index %" PRId64 "\n", val, index);
    else printf("%" PRId64 ": not in the list\n", val);
}

static void print_list(const int64_t *lys, int64_t n) {
    printf("[");
    for (int64_t i = 0; i < n; i++) printf("%s%" PRId64, i ? ", " : "", lys[i]);
    printf("]\n");
}

int main(void) {
    const int64_t numbers[] = {1, 2, 3, 4, 5, 6, 7, 8};
    const int64_t number_vals[] = {3, 1, 8, 0, 9};
    print_list(numbers, LEN(numbers));
    for (int64_t i = 0; i < LEN(number_vals); i++) show(numbers, LEN(numbers), number_vals[i]);

    const int64_t primes[] = {2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31};
    const int64_t prime_vals[] = {2, 3, 13, 29, 31, 1, 12, 40};
    print_list(primes, LEN(primes));
    for (int64_t i = 0; i < LEN(prime_vals); i++) show(primes, LEN(primes), prime_vals[i]);
    return 0;
}
