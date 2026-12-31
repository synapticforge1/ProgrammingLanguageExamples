// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data (Box-Muller instead of the Marsaglia method on rand(), counts instead of stars). See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: none in the standard library; GSL has gsl_ran_gaussian.
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <math.h>

#define NMAX 100000
// Note (C17, Linux and Windows): strict -std=c17 hides M_PI in math.h (macOS keeps it), so it is defined here.
#define PI 3.14159265358979323846


double mean(double* values, int n)
{
    int i;
    double s = 0;

    for ( i = 0; i < n; i++ )
        s += values[i];
    return s / n;
}


double stddev(double* values, int n)
{
    int i;
    double average = mean(values,n);
    double s = 0;

    for ( i = 0; i < n; i++ )
        s += (values[i] - average) * (values[i] - average);
    return sqrt(s / n);
}

/*
 * Uniform random numbers generator - minstd; the result is never 0.
 */
double uniform(void)
{
    static uint64_t state = 1;
    state = state * 48271 % 2147483647;
    return state / 2147483647.0;
}

/*
 * Normal random numbers generator - Box-Muller transform.
 */
double* generate(int n, double average, double deviation)
{
    int i;
    int m = n + n % 2;
    double* values = (double*)calloc(m,sizeof(double));

    if ( values )
    {
        for ( i = 0; i < m; i += 2 )
        {
            double r = deviation * sqrt( -2.0 * log(uniform()) );
            double angle = 2.0 * PI * uniform();
            values[i]   = average + r * cos(angle);
            values[i+1] = average + r * sin(angle);
        }
    }
    return values;
}


void printHistogram(double* values, int n, double low, double high)
{
    const int nbins = 50;
    const double delta = (high - low) / nbins;

    int i,j;
    int* bins = (int*)calloc(nbins,sizeof(int));
    if ( bins != NULL )
    {
        for ( i = 0; i < n; i++ )
        {
            j = (int)( (values[i] - low) / delta );
            if ( j >= nbins ) /* the largest value lies on the last edge */
                j = nbins - 1;
            bins[j]++;
        }

        printf("Histogram data:\n");
        for ( j = 0; j < nbins; j++ )
        {
            double start = low + j * delta;
            printf("Bin %d: [%.2f, %.2f] Count: %d\n", j + 1, start, start + delta, bins[j]);
        }

        free(bins);
    }
}


int main(void)
{
    double* seq;

    if ( (seq = generate(NMAX,50,4)) != NULL )
    {
        double low = seq[0], high = seq[0];
        for ( int i = 1; i < NMAX; i++ )
        {
            low = fmin(low,seq[i]);
            high = fmax(high,seq[i]);
        }

        printf("Sample mean = %.9f; Stddev = %.9f; max = %.9f; min = %.9f for %d values\n",
               mean(seq,NMAX), stddev(seq,NMAX), high, low, NMAX);
        printHistogram(seq,NMAX,low,high);
        free(seq);
        return EXIT_SUCCESS;
    }
    return EXIT_FAILURE;
}
