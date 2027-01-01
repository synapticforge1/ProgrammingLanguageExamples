// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The results go to stdout, the times to stderr.
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

// Only 89 narcissistic numbers exist, 0 included, so the list never needs to grow.
typedef struct {
    uint64_t numbers[89];
    int count;
} Found;

static uint64_t int_pow(uint64_t base, int exponent) {
    uint64_t result = 1;
    while (exponent-- > 0) result *= base;
    return result;
}

// Tests every number; takes the digits off with division and looks their powers up in a table.
static void by_division(int max_len, Found *found) {
    for (int length = 1; length <= max_len; length++) {
        uint64_t power[10];
        for (int d = 0; d < 10; d++) power[d] = int_pow(d, length);
        uint64_t end = int_pow(10, length);
        for (uint64_t n = length == 1 ? 0 : end / 10; n < end; n++) {
            uint64_t total = 0;
            for (uint64_t rest = n; rest > 0; rest /= 10) total += power[rest % 10];
            if (total == n) found->numbers[found->count++] = n;
        }
    }
}

// Tests every number; reads the digits from its text and computes each power again.
static void by_text(int max_len, Found *found) {
    uint64_t end = int_pow(10, max_len);
    for (uint64_t n = 0; n < end; n++) {
        char text[24];
        int length = snprintf(text, sizeof text, "%" PRIu64, n);
        uint64_t total = 0;
        for (const char *c = text; *c != '\0'; c++) total += int_pow(*c - '0', length);
        if (total == n) found->numbers[found->count++] = n;
    }
}

// The third method does not count digits in an array, as the Python version does, but in one 64-bit tally: four bits for
// each digit from 1 to 9 (enough for 15 places). Two combinations are then compared with one ==, and a table with the
// tallies of 0 to 999 handles three digits of a sum at a time. Zeros are not counted: the length of the sum settles them.
static uint64_t tally_of[1000];

static uint64_t tally_digit(int digit) {
    return digit == 0 ? 0 : UINT64_C(1) << (4 * digit);
}

typedef struct {
    uint64_t power[10];
    uint64_t low, high;  // the numbers with the right length: low <= n < high
    Found *found;
} Search;

// A sum is narcissistic when its own digits are the combination that made it.
static inline void check(const Search *s, uint64_t total, uint64_t tally) {
    if (total < s->low || total >= s->high) return;
    uint64_t own = 0;
    for (uint64_t rest = total; rest > 0; rest /= 1000) own += tally_of[rest % 1000];
    if (own == tally) s->found->numbers[s->found->count++] = total;
}

// Adds `places` more digits, none larger than `digit`. The last place has its own loop, which saves a call per combination.
static void extend(const Search *s, int places, int digit, uint64_t total, uint64_t tally) {
    if (places == 1) {
        for (int d = digit; d >= 0; d--) check(s, total + s->power[d], tally + tally_digit(d));
        return;
    }
    for (int d = digit; d >= 0; d--) extend(s, places - 1, d, total + s->power[d], tally + tally_digit(d));
}

static int compare(const void *a, const void *b) {
    uint64_t x = *(const uint64_t *)a, y = *(const uint64_t *)b;
    return (x > y) - (x < y);
}

// Tries each combination of digits once.
static void by_combinations(int max_len, Found *found) {
    for (int n = 0; n < 1000; n++) tally_of[n] = tally_digit(n / 100) + tally_digit(n / 10 % 10) + tally_digit(n % 10);
    for (int length = 1; length <= max_len; length++) {
        Search s = {.low = length == 1 ? 0 : int_pow(10, length - 1), .high = int_pow(10, length), .found = found};
        for (int d = 0; d < 10; d++) s.power[d] = int_pow(d, length);
        extend(&s, length, 9, 0, 0);
    }
    qsort(found->numbers, found->count, sizeof found->numbers[0], compare);
}

static void report(const char *name, void (*search)(int, Found *), int max_len) {
    Found found = {0};
    clock_t start = clock();
    search(max_len, &found);
    double ms = (double)(clock() - start) * 1000.0 / CLOCKS_PER_SEC;
    printf("%s, up to %d digits: %d found\n", name, max_len, found.count);
    for (int i = 0; i < found.count; i++) printf("%s%" PRIu64, i ? " " : "", found.numbers[i]);
    printf("\n");
    fprintf(stderr, "%s, up to %d digits: %.3f ms\n", name, max_len, ms);
}

int main(void) {
    report("Every number, by division", by_division, 6);
    report("Every number, by text", by_text, 6);
    report("Each combination of digits", by_combinations, 6);
    report("Each combination of digits", by_combinations, 15);
    return 0;
}
