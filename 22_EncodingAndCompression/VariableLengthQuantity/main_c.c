// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdint.h>

/* Returns the number of octets written. */
int to_seq(uint64_t x, uint8_t *out)
{
	int i, j;
	for (i = 9; i > 0; i--) {
		if (x & 127ULL << i * 7) break;
	}
	for (j = 0; j <= i; j++)
		out[j] = ((x >> ((i - j) * 7)) & 127) | 128;

	out[i] ^= 128;
	return i + 1;
}

uint64_t from_seq(uint8_t *in)
{
	uint64_t r = 0;

	do {
		r = (r << 7) | (uint64_t)(*in & 127);
	} while (*in++ & 128);

	return r;
}

/* Printing for the shared output: octets as groups of eight bits joined by '_'. */
static void put_octet(char **p, unsigned b, int first)
{
	int k;
	if (!first) *(*p)++ = '_';
	for (k = 7; k >= 0; k--) *(*p)++ = ((b >> k) & 1) ? '1' : '0';
}

static void bin_str(uint64_t x, char *out)
{
	int n = 1, i;
	while (n < 8 && (x >> (8 * n))) n++;
	for (i = n - 1; i >= 0; i--) put_octet(&out, (unsigned)((x >> (8 * i)) & 255), i == n - 1);
	*out = 0;
}

/* Octets as the shared output shows them: most significant group first, continuation flag set on all but the first. */
static void vlq_str(const uint8_t *s, int n, char *out)
{
	int i;
	for (i = 0; i < n; i++) put_octet(&out, (s[i] & 127u) | (i ? 128u : 0u), i == 0);
	*out = 0;
}

int main()
{
	uint8_t s[10];
	uint64_t x[] = { 254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff };

	int j;
	for (j = 0; j < (int)(sizeof(x)/sizeof(x[0])); j++) {
		char b[40], v[60];
		int n = to_seq(x[j], s);
		bin_str(x[j], b);
		vlq_str(s, n, v);
		printf("int: %7llu bin: %26s vlq: %35s vlq->int: %7llu\n",
		       (unsigned long long)x[j], b, v, (unsigned long long)from_seq(s));
	}

	return 0;
}
