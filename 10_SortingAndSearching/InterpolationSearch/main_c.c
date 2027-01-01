// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.
#include <stdint.h>
#include <stdio.h>

static int64_t interpolation_search(const int64_t *a, int64_t n, int64_t val) {
    int64_t low = 0, high = n - 1;
    while (low <= high && val >= a[low] && val <= a[high]) {
        if (a[low] == a[high]) return low;  // val lies between two equal numbers, so it is that number
        int64_t index = low + (int64_t)((double)(high - low) / (double)(a[high] - a[low]) * (double)(val - a[low]));
        if (a[index] == val) return index;
        if (a[index] < val) low = index + 1;
        else high = index - 1;
    }
    return -1;
}

static void print_list(const int64_t *a, int64_t n) {
    for (int64_t i = 0; i < n; i++) printf("%s%lld", i ? ", " : "[", (long long)a[i]);
    printf("]\n");
}

static void show(const int64_t *a, int64_t n, int64_t val) {
    int64_t index = interpolation_search(a, n, val);
    if (index >= 0) printf("%lld: index %lld\n", (long long)val, (long long)index);
    else printf("%lld: not in the list\n", (long long)val);
}

static void search_all(const int64_t *a, int64_t n, const int64_t *vals, int64_t count) {
    print_list(a, n);
    for (int64_t i = 0; i < count; i++) show(a, n, vals[i]);
}

#define LEN(x) ((int64_t)(sizeof(x) / sizeof((x)[0])))

int main(void) {
    const int64_t numbers[] = {1, 2, 3, 4, 5, 6, 7, 8};
    const int64_t number_vals[] = {6, 1, 8, 0, 9};
    search_all(numbers, LEN(numbers), number_vals, LEN(number_vals));

    const int64_t primes[] = {2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31};
    const int64_t prime_vals[] = {2, 3, 13, 29, 31, 1, 12, 40};
    search_all(primes, LEN(primes), prime_vals, LEN(prime_vals));

    const int64_t single[] = {4};
    search_all(single, LEN(single), single, LEN(single));
    return 0;
}
