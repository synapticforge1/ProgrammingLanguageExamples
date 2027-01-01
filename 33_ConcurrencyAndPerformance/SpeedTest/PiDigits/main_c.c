// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
#include <gmp.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define BILLION 1000000000u

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are all 2
// when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit of pi.
// A digit can still change because of a later one, so this makes 10 more digits than needed.
static void one_digit_at_a_time(int n, char *digits) {
    int passes = n + 10, places = passes * 10 / 3 + 10;
    int *rest = malloc(places * sizeof *rest);
    if (!rest) exit(1);
    for (int i = 0; i < places; i++) rest[i] = 2;
    for (int done = 0; done < passes; done++) {
        int carry = 0;
        for (int i = places - 1; i > 0; i--) {
            int number = rest[i] * 10 + carry;
            rest[i] = number % (2 * i + 1);
            carry = number / (2 * i + 1) * i;
        }
        int number = rest[0] * 10 + carry;
        int digit = number / 10;
        rest[0] = number % 10;
        // A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
        if (digit == 10) {
            digit = 0;
            int i = done - 1;
            while (digits[i] == '9') digits[i--] = '0';
            digits[i]++;
        }
        digits[done] = (char)('0' + digit);
    }
    free(rest);
}

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can leave
// out the last 30 places of the one before. The last group is a spare one.
static void nine_digits_at_a_time(int n, char *digits) {
    int passes = (n + 7) / 9 + 1, places = passes * 30 + 10;
    uint32_t *rest = malloc(places * sizeof *rest), *groups = malloc(passes * sizeof *groups);
    if (!rest || !groups) exit(1);
    for (int i = 0; i < places; i++) rest[i] = 2;
    for (int done = 0; done < passes; done++) {
        uint64_t carry = 0;
        for (uint64_t i = (uint64_t)(passes - done) * 30 + 9; i > 0; i--) {
            uint64_t number = (uint64_t)rest[i] * BILLION + carry;
            uint64_t whole = number / (2 * i + 1);
            rest[i] = (uint32_t)(number - whole * (2 * i + 1));
            carry = whole * i;
        }
        if (done == 0) {
            carry += 2ull * BILLION; // the first group is 3141592653
        } else if (carry >= BILLION) {
            carry -= BILLION;
            int i = done - 1;
            while (groups[i] == BILLION - 1) groups[i--] = 0;
            groups[i]++;
        }
        groups[done] = (uint32_t)carry;
    }
    // The first group has ten digits and the others nine.
    for (int g = 0, end = 10; g < passes; g++, end += 9)
        for (int i = end - 1; i >= (g ? end - 9 : 0); i--, groups[g] /= 10) digits[i] = (char)('0' + groups[g] % 10);
    free(rest);
    free(groups);
}

// mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
static void set(mpz_t number, uint64_t value) { mpz_import(number, 1, -1, sizeof value, 0, 0, &value); }

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them have
// in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
static void add_terms(int a, int b, mpz_t p, mpz_t q, mpz_t t) {
    if (b - a <= 32) {
        mpz_t factor;
        mpz_init(factor);
        mpz_set_ui(p, 1);
        mpz_set_ui(q, 1);
        mpz_set_ui(t, 0);
        for (uint64_t k = a; k < (uint64_t)b; k++) {
            if (k > 0) {
                set(factor, (6 * k - 5) * (2 * k - 1) * (6 * k - 1));
                mpz_mul(p, p, factor);
                set(factor, k * k * k);
                mpz_mul(q, q, factor);
                mpz_mul(t, t, factor);
                set(factor, 10939058860032000);
                mpz_mul(q, q, factor);
                mpz_mul(t, t, factor);
            }
            set(factor, 545140134 * k + 13591409);
            if (k % 2) mpz_submul(t, p, factor);
            else mpz_addmul(t, p, factor);
        }
        mpz_clear(factor);
        return;
    }
    int middle = (a + b) / 2;
    mpz_t p2, q2, t2;
    mpz_inits(p2, q2, t2, NULL);
    add_terms(a, middle, p, q, t);
    add_terms(middle, b, p2, q2, t2);
    mpz_mul(t, t, q2);
    mpz_addmul(t, p, t2);
    mpz_mul(p, p, p2);
    mpz_mul(q, q, q2);
    mpz_clears(p2, q2, t2, NULL);
}

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
static void all_at_once(int n, char *digits) {
    mpz_t p, q, t, root;
    mpz_inits(p, q, t, root, NULL);
    add_terms(0, n / 14 + 2, p, q, t);
    mpz_ui_pow_ui(root, 10, 2 * n + 10);
    mpz_mul_ui(root, root, 10005);
    mpz_sqrt(root, root); // has 6 digits more than needed
    mpz_mul(q, q, root);
    mpz_mul_ui(q, q, 426880);
    mpz_mul_ui(t, t, 1000000);
    mpz_tdiv_q(q, q, t);
    mpz_get_str(digits, 10, q);
    mpz_clears(p, q, t, root, NULL);
}

static void report(const char *name, int n, void (*pi_digits)(int, char *)) {
    char *digits = malloc(n + 20); // room for the spare digits
    if (!digits) exit(1);
    clock_t start = clock();
    pi_digits(n, digits);
    double ms = (double)(clock() - start) * 1000.0 / CLOCKS_PER_SEC;
    digits[n] = 0;
    int sum = 0;
    for (int i = 0; i < n; i++) sum += digits[i] - '0';
    printf("%s, %d digits: ends in %s, sum of the digits = %d\n", name, n, digits + n - 10, sum);
    fprintf(stderr, "%s, %d digits: %.3f ms\n", name, n, ms);
    free(digits);
}

int main(void) {
    report("One digit at a time", 1000, one_digit_at_a_time);
    report("Nine digits at a time", 1000, nine_digits_at_a_time);
    report("All at once", 1000, all_at_once);
    report("All at once", 10000, all_at_once);
    return 0;
}
