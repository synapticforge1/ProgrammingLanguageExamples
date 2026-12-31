// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data and to a fixed number of throws instead of an error tolerance. See ATTRIBUTION.md.
// Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
// A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
#include <stdio.h>

#define M 2147483647LL

static long long state = 1;

static long long coordinate(void)
{
	state = state * 48271 % M;
	return 2 * state - M;
}

double pi(unsigned long sampled)
{
	long long x, y;
	unsigned long hit = 0, i;

	for (i = sampled; i; i--) {
		x = coordinate();
		y = coordinate();
		if (x * x + y * y < M * M) hit ++;
	}

	return 4 * (double) hit / sampled;
}

int main(void)
{
	printf("%.7f\n", pi(1000));
	printf("%.7f\n", pi(1000000));
	printf("%.7f\n", pi(10000000));
	return 0;
}
