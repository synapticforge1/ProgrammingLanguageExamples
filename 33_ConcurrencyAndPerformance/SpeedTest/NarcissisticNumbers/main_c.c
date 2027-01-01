// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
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

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
enum { PARTS = 4, PART_DIGITS = 15, MAX_DIGITS = PARTS * PART_DIGITS };
#define PART_LIMIT UINT64_C(1000000000000000)

typedef struct {
    uint64_t part[PARTS];
} Sum;

typedef struct {
    int8_t of[10];
} Counts;

typedef struct {
    uint64_t unit[PART_DIGITS];  // what one of each digit in a part is worth: 10^14 to 1
    Sum power[10];
    Counts count;
    int length;
    char found[89][MAX_DIGITS + 1];  // as text, with zeros in front
    int found_count;
} Fitting;

// Returns sum + times * power.
static Sum add(Sum sum, const Sum *power, int times) {
    uint64_t carry = 0;
    for (int i = PARTS - 1; i >= 0; i--) {
        uint64_t part = sum.part[i] + power->part[i] * times + carry;
        carry = part / PART_LIMIT;
        sum.part[i] = part % PART_LIMIT;
    }
    return sum;
}

static int digit_at(const Fitting *f, const Sum *sum, int place) {
    return sum->part[place / PART_DIGITS] / f->unit[place % PART_DIGITS] % 10;
}

// Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
// how often each digit is among them, and `small` how many of them are `digit` or less.
static void fill(Fitting *f, int digit, int places, Sum total, int fixed, Counts seen, int small) {
    const Sum top = add(total, &f->power[digit], places);
    const int first = MAX_DIGITS - f->length;  // the place of the first digit; those before it must stay 0
    for (; fixed < MAX_DIGITS; fixed++) {
        int d = digit_at(f, &total, fixed);
        if (d != digit_at(f, &top, fixed)) break;
        if (fixed < first) {
            if (d != 0) return;
            continue;
        }
        if (d == 0 && fixed == first && f->length > 1) return;
        seen.of[d]++;
        if (d > digit ? seen.of[d] > f->count.of[d] : ++small > places) return;
    }
    if (fixed == MAX_DIGITS) {  // the limits are equal, and every digit fits
        char *text = f->found[f->found_count++];
        for (int i = 0; i < MAX_DIGITS; i++) text[i] = '0' + digit_at(f, &total, i);
        return;
    }
    small -= seen.of[digit];
    for (int times = seen.of[digit]; times <= places - small; times++) {
        f->count.of[digit] = times;
        fill(f, digit - 1, places - times, add(total, &f->power[digit], times), fixed, seen, small);
    }
}

static int compare_texts(const void *a, const void *b) {
    return strcmp(a, b);
}

static void by_fitting(int max_len, Fitting *f) {
    for (int i = 0; i < PART_DIGITS; i++) f->unit[i] = int_pow(10, PART_DIGITS - 1 - i);
    const Sum zero = {0};
    for (int d = 0; d < 10; d++) f->power[d].part[PARTS - 1] = 1;
    for (f->length = 1; f->length <= max_len; f->length++) {
        for (int d = 0; d < 10; d++) f->power[d] = add(zero, &f->power[d], d);
        fill(f, 9, f->length, zero, 0, (Counts){0}, 0);
    }
    qsort(f->found, f->found_count, sizeof f->found[0], compare_texts);
}

static void report_fitting(int max_len) {
    const char *name = "Combinations that still fit";
    static Fitting f;
    f = (Fitting){0};
    clock_t start = clock();
    by_fitting(max_len, &f);
    double ms = (double)(clock() - start) * 1000.0 / CLOCKS_PER_SEC;
    printf("%s, up to %d digits: %d found\n", name, max_len, f.found_count);
    for (int i = 0; i < f.found_count; i++) {
        const char *text = f.found[i];
        while (*text == '0' && text[1] != '\0') text++;
        printf("%s%s", i ? " " : "", text);
    }
    printf("\n");
    fprintf(stderr, "%s, up to %d digits: %.3f ms\n", name, max_len, ms);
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
    report_fitting(15);
    report_fitting(60);
    return 0;
}
