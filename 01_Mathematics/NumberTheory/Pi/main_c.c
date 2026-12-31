// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for the toolchain: it uses GMP, which `zig run` does not have, so the few operations it needs are a small digit-array integer (base 10^9 limbs). See ATTRIBUTION.md.
// Machin's formula, pi = 16 atan(1/5) - 4 atan(1/239), recomputed with twice the digits whenever they run out. The endless
// loop stops after the shared 1000 digits, printed 40 per line without the decimal point, and starts at 256 digits, not 16384.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define BASE 1000000000u
#define DIGITS 1000

typedef struct { uint32_t *d; size_t n; } Big;   // little-endian base-10^9 limbs; n = 0 is zero

static void big_reserve(Big *a, size_t n)
{
	a->d = realloc(a->d, n * sizeof(uint32_t));
	if (!a->d) exit(1);
}

static void big_set(Big *res, const Big *a)
{
	if (a->n) {
		big_reserve(res, a->n);
		memcpy(res->d, a->d, a->n * sizeof(uint32_t));
	}
	res->n = a->n;
}

// res = 10^e
static void big_pow10(Big *res, size_t e)
{
	uint32_t top = 1;
	res->n = e / 9 + 1;
	big_reserve(res, res->n);
	memset(res->d, 0, res->n * sizeof(uint32_t));
	for (size_t i = 0; i < e % 9; i++) top *= 10;
	res->d[res->n - 1] = top;
}

// res = a / m, rounded down
static void big_div_ui(Big *res, const Big *a, uint32_t m)
{
	uint64_t rem = 0;
	if (res != a) big_set(res, a);
	for (size_t i = res->n; i-- > 0;) {
		uint64_t cur = rem * BASE + res->d[i];
		res->d[i] = (uint32_t)(cur / m);
		rem = cur % m;
	}
	while (res->n && res->d[res->n - 1] == 0) res->n--;
}

static void big_mul_ui(Big *a, uint32_t m)
{
	uint64_t carry = 0;
	for (size_t i = 0; i < a->n; i++) {
		uint64_t cur = (uint64_t)a->d[i] * m + carry;
		a->d[i] = (uint32_t)(cur % BASE);
		carry = cur / BASE;
	}
	if (carry) {
		big_reserve(a, a->n + 1);
		a->d[a->n++] = (uint32_t)carry;
	}
}

static void big_add(Big *a, const Big *b)
{
	uint32_t carry = 0;
	size_t n = a->n > b->n ? a->n : b->n;
	big_reserve(a, n + 1);
	for (size_t i = 0; i < n; i++) {
		uint32_t cur = (i < a->n ? a->d[i] : 0) + (i < b->n ? b->d[i] : 0) + carry;
		carry = cur >= BASE;
		a->d[i] = carry ? cur - BASE : cur;
	}
	a->n = n;
	if (carry) a->d[a->n++] = 1;
}

// a -= b, for a >= b
static void big_sub(Big *a, const Big *b)
{
	int32_t borrow = 0;
	for (size_t i = 0; i < a->n; i++) {
		int32_t cur = (int32_t)a->d[i] - (int32_t)(i < b->n ? b->d[i] : 0) - borrow;
		borrow = cur < 0;
		a->d[i] = (uint32_t)(borrow ? cur + (int32_t)BASE : cur);
	}
	while (a->n && a->d[a->n - 1] == 0) a->n--;
}

static char *big_str(const Big *a, size_t *len)
{
	char *s = malloc(a->n * 9 + 2), *p = s;
	if (!s) exit(1);
	p += sprintf(p, "%u", a->n ? a->d[a->n - 1] : 0);
	for (size_t i = a->n; i-- > 1;) p += sprintf(p, "%09u", a->d[i - 1]);
	*len = (size_t)(p - s);
	return s;
}

Big tmp1, tmp2, t5, t239, pows;
void actan(Big *res, uint32_t base, const Big *pows)
{
	int neg = 1;
	big_div_ui(res, pows, base);
	big_set(&tmp1, res);
	for (uint32_t i = 3; ; i += 2) {
		big_div_ui(&tmp1, &tmp1, base * base);
		big_div_ui(&tmp2, &tmp1, i);
		if (tmp2.n == 0) break;
		if (neg) big_sub(res, &tmp2);
		else	  big_add(res, &tmp2);
		neg = !neg;
	}
}

char * get_digits(size_t n, size_t* len)
{
	big_pow10(&pows, n + 20);

	actan(&t5, 5, &pows);
	big_mul_ui(&t5, 16);

	actan(&t239, 239, &pows);
	big_mul_ui(&t239, 4);

	big_sub(&t5, &t239);
	/* drop the 20 guard digits: 10^20 = 10^9 * 10^9 * 100 */
	big_div_ui(&t5, &t5, BASE);
	big_div_ui(&t5, &t5, BASE);
	big_div_ui(&t5, &t5, 100);

	return big_str(&t5, len);
}

int main(void)
{
	size_t accu = 256, done = 0, got;
	char *s;

	while (done < DIGITS) {
		s = get_digits(accu, &got);

		/* write out digits up to the last one not preceding a 0 or 9*/
		got -= 1;
		while (s[got] == '0' || s[got] == '9') got--;

		for (; done < got && done < DIGITS; done++) {
			putchar(s[done]);
			if (done % 40 == 39) putchar('\n');
		}
		free(s);

		/* double the desired digits; slows down at least cubically */
		accu *= 2;
	}

	free(tmp1.d);
	free(tmp2.d);
	free(t5.d);
	free(t239.d);
	free(pows.d);
	return 0;
}
