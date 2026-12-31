// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data and output format (lengths 1 to 8, ascending, each on one line like main_py.py; unsigned 64-bit integers instead of GMP, results sorted before printing). See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>

#define MAX_LEN 8

typedef unsigned long long u64;

u64 power[10];
u64 dsum[MAX_LEN + 1];
int cnt[10], len;
u64 results[1000];
int nres;

int cmp(const void *a, const void *b)
{
	u64 x = *(const u64 *)a, y = *(const u64 *)b;
	return x < y ? -1 : x > y;
}

void check_perm(void)
{
	char s[MAX_LEN + 21];
	int i, c, out[10] = { 0 };

	sprintf(s, "%llu", dsum[0]);
	for (i = 0; s[i]; i++) {
		c = s[i]-'0';
		if (++out[c] > cnt[c]) return;
	}

	if (i == len)
		results[nres++] = dsum[0];
}

void narc_(int pos, int d)
{
	if (!pos) {
		check_perm();
		return;
	}

	do {
		dsum[pos-1] = dsum[pos] + power[d];
		++cnt[d];
		narc_(pos - 1, d);
		--cnt[d];
	} while (d--);
}

void narc(int n)
{
	int i, j;
	len = n;
	for (i = 0; i < 10; i++) {
		power[i] = 1;
		for (j = 0; j < n; j++) power[i] *= i;
	}

	dsum[n] = 0;
	nres = 0;
	narc_(n, 9);
	qsort(results, nres, sizeof(u64), cmp);

	printf("length %d: ", n);
	for (i = 0; i < nres; i++) printf("%llu ", results[i]);
	putchar('\n');
}

int main(void)
{
	int i;

	for (i = 1; i <= MAX_LEN; i++) narc(i);

	return 0;
}
