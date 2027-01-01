// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.
#include <math.h>
#include <stdint.h>
#include <stdio.h>

static int64_t min(int64_t x, int64_t y) { return x < y ? x : y; }

static int64_t jump_search(const int64_t *a, int64_t n, int64_t val) {
    int64_t jump = (int64_t)sqrt((double)n);
    int64_t left = 0, right = 0;
    while (left < n && a[left] <= val) {
        right = min(n - 1, left + jump);
        if (a[left] <= val && a[right] >= val) break;
        left += jump;
    }
    if (left >= n || a[left] > val) return -1;
    right = min(n - 1, right);
    for (int64_t i = left; i <= right && a[i] <= val; i++) {
        if (a[i] == val) return i;
    }
    return -1;
}

static void print_list(const int64_t *a, int64_t n) {
    for (int64_t i = 0; i < n; i++) printf("%s%lld", i ? ", " : "[", (long long)a[i]);
    printf("]\n");
}

static void show(const int64_t *a, int64_t n, int64_t val) {
    int64_t index = jump_search(a, n, val);
    if (index >= 0) printf("%lld: index %lld\n", (long long)val, (long long)index);
    else printf("%lld: not in the list\n", (long long)val);
}

static void search_all(const int64_t *a, int64_t n, const int64_t *vals, int64_t count) {
    print_list(a, n);
    for (int64_t i = 0; i < count; i++) show(a, n, vals[i]);
}

#define LEN(x) ((int64_t)(sizeof(x) / sizeof((x)[0])))

int main(void) {
    const int64_t numbers[] = {1, 2, 3, 4, 5, 6, 7, 8, 9};
    const int64_t number_vals[] = {5, 1, 9, 0, 10};
    search_all(numbers, LEN(numbers), number_vals, LEN(number_vals));

    const int64_t primes[] = {2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31};
    const int64_t prime_vals[] = {2, 3, 13, 29, 31, 1, 12, 40};
    search_all(primes, LEN(primes), prime_vals, LEN(prime_vals));
    return 0;
}
