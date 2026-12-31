// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The Rosetta Code program reads the Fibonacci numbers from a file; here they are computed exactly, in limbs of 18 decimal digits.
// Doubles replace its floats, whose precision is too low for the sixth decimal of the expected values.
#include <stdint.h>
#include <stdio.h>
#include <math.h>

#define COUNT 1000
#define LIMBS 12 /* 12 * 18 digits; F(1000) has 209 */
#define BASE 1000000000000000000ULL

double *benford_distribution(void)
{
    static double prob[9];
    for (int i = 1; i < 10; i++)
        prob[i - 1] = log10(1 + 1.0 / i);

    return prob;
}

/* the first decimal digit of a number whose lowest limb comes first */
int first_digit(const uint64_t *number)
{
    int top = LIMBS - 1;
    while (top > 0 && number[top] == 0)
        top--;

    uint64_t limb = number[top];
    while (limb >= 10)
        limb /= 10;

    return (int) limb;
}

double *get_actual_distribution(int total)
{
    int tally[9] = { 0 };
    uint64_t a[LIMBS] = { 1 }, b[LIMBS] = { 1 };
    for (int n = 0; n < total; n++)
    {
        tally[first_digit(a) - 1]++;

        /* a, b = b, a + b */
        uint64_t carry = 0;
        for (int i = 0; i < LIMBS; i++)
        {
            uint64_t sum = a[i] + b[i] + carry;
            carry = sum >= BASE;
            a[i] = b[i];
            b[i] = carry ? sum - BASE : sum;
        }
    }

    static double freq[9];
    for (int i = 0; i < 9; i++)
        freq[i] = tally[i] / (double) total;

    return freq;
}

int main(void)
{
    double *actual = get_actual_distribution(COUNT);
    double *expected = benford_distribution();

    printf("%-12s%-12s%-12s\n", "digit", "actual", "expected");
    for (int i = 0; i < 9; i++)
        printf("%-12d%-12.6f%-12.6f\n", i + 1, actual[i], expected[i]);

    return 0;
}
