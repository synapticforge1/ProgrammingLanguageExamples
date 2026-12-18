// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>

// Park-Miller "minstd" generator, the same in every language: state starts at 1.
static unsigned long long state = 1;

static int irand(int n)
{
	state = state * 48271 % 2147483647;
	return (int)(state % n);
}

static int one_of_n(int n)
{
	int i, r = 0;
	for (i = 1; i < n; i++) if (!irand(i + 1)) r = i;
	return r;
}

int main(void)
{
	int i, r[10] = {0};

	for (i = 0; i < 1000000; i++, r[one_of_n(10)]++);
	printf("[");
	for (i = 0; i < 10; i++)
		printf("%d%s", r[i], i == 9 ? "]\n" : ", ");

	return 0;
}
