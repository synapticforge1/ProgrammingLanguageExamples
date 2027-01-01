// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>

#define LEN(a) ((int64_t)(sizeof(a) / sizeof((a)[0])))

static int64_t fibonacci_search(const int64_t *lys, int64_t n, int64_t val) {
    int64_t fib_m_minus_2 = 0;
    int64_t fib_m_minus_1 = 1;
    int64_t fib_m = fib_m_minus_1 + fib_m_minus_2;
    while (fib_m < n) {
        fib_m_minus_2 = fib_m_minus_1;
        fib_m_minus_1 = fib_m;
        fib_m = fib_m_minus_1 + fib_m_minus_2;
    }
    int64_t index = -1;
    while (fib_m > 1) {
        int64_t i = index + fib_m_minus_2;
        if (i > n - 1) i = n - 1;
        if (lys[i] < val) {
            fib_m = fib_m_minus_1;
            fib_m_minus_1 = fib_m_minus_2;
            fib_m_minus_2 = fib_m - fib_m_minus_1;
            index = i;
        } else if (lys[i] > val) {
            fib_m = fib_m_minus_2;
            fib_m_minus_1 = fib_m_minus_1 - fib_m_minus_2;
            fib_m_minus_2 = fib_m - fib_m_minus_1;
        } else {
            return i;
        }
    }
    if (fib_m_minus_1 != 0 && index < n - 1 && lys[index + 1] == val) return index + 1;
    return -1;
}

static void show(const int64_t *lys, int64_t n, int64_t val) {
    int64_t index = fibonacci_search(lys, n, val);
    if (index >= 0) printf("%" PRId64 ": index %" PRId64 "\n", val, index);
    else printf("%" PRId64 ": not in the list\n", val);
}

static void print_list(const int64_t *lys, int64_t n) {
    printf("[");
    for (int64_t i = 0; i < n; i++) printf("%s%" PRId64, i ? ", " : "", lys[i]);
    printf("]\n");
}

int main(void) {
    const int64_t numbers[] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11};
    const int64_t number_vals[] = {6, 1, 11, 0, 12};
    print_list(numbers, LEN(numbers));
    for (int64_t i = 0; i < LEN(number_vals); i++) show(numbers, LEN(numbers), number_vals[i]);

    const int64_t primes[] = {2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31};
    const int64_t prime_vals[] = {2, 3, 13, 29, 31, 1, 12, 40};
    print_list(primes, LEN(primes));
    for (int64_t i = 0; i < LEN(prime_vals); i++) show(primes, LEN(primes), prime_vals[i]);
    return 0;
}
