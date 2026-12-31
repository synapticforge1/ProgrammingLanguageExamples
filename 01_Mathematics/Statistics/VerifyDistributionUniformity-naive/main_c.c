// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
#include <stdlib.h>
#include <stdio.h>

#define M 2147483647LL

static long long state = 1;

static int rand5(void)
{
	state = state * 48271 % M;
	return (int)(state * 5 / M) + 1;
}

/* assumes gen() returns a value from 1 to n */
int check(int (*gen)(void), int n, int cnt, double delta) /* delta is relative */
{
	int i = cnt, *bins = calloc(n, sizeof(int)), flat = 1;
	int expected = cnt / n, max_error = (int)(expected * delta);
	while (i--) bins[gen() - 1]++;

	printf("Repetitions = %d, Expected = %d\n", cnt, expected);
	printf("Tolerance = %g%%, Max Error = %d\n\n", delta * 100, max_error);
	printf("Integer   Occurrences   Error  Acceptable\n");
	for (i = 0; i < n; i++) {
		int error = abs(bins[i] - expected);
		int ok = error <= max_error;
		if (!ok) flat = 0;
		printf("  %d        %5d      %5d     %s\n", i + 1, bins[i], error, ok ? "Yes" : "No");
	}
	free(bins);
	return flat;
}

int main(void)
{
	printf("\nAcceptable overall: %s\n", check(rand5, 5, 1000000, 0.005) ? "Yes" : "No");
	printf("\n");
	printf("\nAcceptable overall: %s\n", check(rand5, 5, 100000, 0.005) ? "Yes" : "No");
	return 0;
}
