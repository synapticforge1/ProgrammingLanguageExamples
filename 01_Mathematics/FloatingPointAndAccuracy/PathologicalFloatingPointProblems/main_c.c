// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for the shared test data: this toolchain has no GMP, so the mpq/mpf numbers are a small decimal big integer written here. See ATTRIBUTION.md.
// The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).
#include <stdio.h>
#include <string.h>

#define CAP 1200

// unsigned big integer: decimal digits, least significant first, no leading zeros (len 0 is zero)
typedef struct {
	int len;
	unsigned char d[CAP];
} Big;

static void big_set(Big *a, long v) {
	a->len = 0;
	while (v > 0) {
		a->d[a->len++] = (unsigned char)(v % 10);
		v /= 10;
	}
}

static void big_from_str(Big *a, const char *s) {
	int n = (int)strlen(s);
	a->len = n;
	for (int i = 0; i < n; i++) a->d[i] = (unsigned char)(s[n - 1 - i] - '0');
	while (a->len > 0 && a->d[a->len - 1] == 0) a->len--;
}

static void big_pow10(Big *a, int s) {
	a->len = s + 1;
	memset(a->d, 0, (size_t)s);
	a->d[s] = 1;
}

static void big_mul_small(Big *a, long k) {
	long carry = 0;
	for (int i = 0; i < a->len; i++) {
		long v = a->d[i] * k + carry;
		a->d[i] = (unsigned char)(v % 10);
		carry = v / 10;
	}
	while (carry > 0) {
		a->d[a->len++] = (unsigned char)(carry % 10);
		carry /= 10;
	}
}

static int big_cmp(const Big *a, const Big *b) {
	if (a->len != b->len) return a->len < b->len ? -1 : 1;
	for (int i = a->len - 1; i >= 0; i--)
		if (a->d[i] != b->d[i]) return a->d[i] < b->d[i] ? -1 : 1;
	return 0;
}

static void big_add(Big *a, const Big *b) {
	int n = a->len > b->len ? a->len : b->len;
	int carry = 0;
	for (int i = 0; i < n; i++) {
		int v = (i < a->len ? a->d[i] : 0) + (i < b->len ? b->d[i] : 0) + carry;
		a->d[i] = (unsigned char)(v % 10);
		carry = v / 10;
	}
	a->len = n;
	if (carry) a->d[a->len++] = (unsigned char)carry;
}

// a -= b, requires a >= b
static void big_sub(Big *a, const Big *b) {
	int borrow = 0;
	for (int i = 0; i < a->len; i++) {
		int v = a->d[i] - (i < b->len ? b->d[i] : 0) - borrow;
		borrow = v < 0;
		a->d[i] = (unsigned char)(v < 0 ? v + 10 : v);
	}
	while (a->len > 0 && a->d[a->len - 1] == 0) a->len--;
}

// drops the k lowest digits
static void big_shr(Big *a, int k) {
	if (k >= a->len) {
		a->len = 0;
		return;
	}
	memmove(a->d, a->d + k, (size_t)(a->len - k));
	a->len -= k;
}

// num / den with 16 decimals, half up (num, den > 0), written to out
static void div16(const Big *num, const Big *den, char *out) {
	Big r = *num;
	int q0 = 0;
	while (big_cmp(&r, den) >= 0) {
		big_sub(&r, den);
		q0++;
	}
	int f[17];
	for (int i = 0; i < 17; i++) {
		big_mul_small(&r, 10);
		int d = 0;
		while (big_cmp(&r, den) >= 0) {
			big_sub(&r, den);
			d++;
		}
		f[i] = d;
	}
	if (f[16] >= 5) {
		int i = 15;
		while (i >= 0 && f[i] == 9) f[i--] = 0;
		if (i >= 0) f[i]++;
		else q0++;
	}
	int n = sprintf(out, "%d.", q0);
	for (int i = 0; i < 16; i++) out[n++] = (char)('0' + f[i]);
	out[n] = 0;
}

static void pathologicalSeries(void) {
	// v(n) = M(n) / M(n-1) with M(k+1) = 111 M(k) - 1130 M(k-1) + 3000 M(k-2): the same sequence, in exact integers
	// (M(k) = -N(k) for k >= 2, where N(0) = 1, N(1) = 2, N(2) = -8; M(2), M(3), M(4) = 8, 148, 1388)
	static Big m[101];
	big_set(&m[2], 8);
	big_set(&m[3], 148);
	big_set(&m[4], 1388);
	for (int k = 4; k < 100; k++) {
		Big t = m[k - 2];
		big_mul_small(&t, 3000);
		m[k + 1] = m[k];
		big_mul_small(&m[k + 1], 111);
		big_add(&m[k + 1], &t);
		t = m[k - 1];
		big_mul_small(&t, 1130);
		big_sub(&m[k + 1], &t);
	}
	int shown[] = {3, 4, 5, 6, 7, 8, 20, 30, 50, 100};
	char out[64];
	for (int i = 0; i < 10; i++) {
		div16(&m[shown[i]], &m[shown[i] - 1], out);
		printf("%4d -> %s\n", shown[i], out);
	}
	printf("\n");
}

static const char *E = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351";

// value = m / 10^s, rounded to 500 significant digits, half to even
static void round500(Big *m, int *s) {
	if (m->len <= 500) return;
	int k = m->len - 500;
	int c;
	if (m->d[k - 1] != 5) {
		c = m->d[k - 1] > 5 ? 1 : -1;
	} else {
		c = 0;
		for (int i = 0; i < k - 1; i++)
			if (m->d[i] != 0) c = 1;
	}
	big_shr(m, k);
	*s -= k;
	if (c > 0 || (c == 0 && (m->d[0] & 1))) {
		Big one;
		big_set(&one, 1);
		big_add(m, &one);
		if (m->len > 500) {
			big_shr(m, 1);
			*s -= 1;
		}
	}
}

// the balance after the given years as 16-decimal text
static void balance(int years, char *out) {
	char digits[600];
	int n = 0;
	for (const char *p = E; *p; p++)
		if (*p != '.') digits[n++] = *p;
	digits[n] = 0;
	static Big m, p;
	int s = n - 1, neg = 0;
	big_from_str(&m, digits);
	big_pow10(&p, s);
	big_sub(&m, &p);
	round500(&m, &s);
	for (int year = 1; year <= years; year++) {
		big_mul_small(&m, year);
		round500(&m, &s);
		big_pow10(&p, s);
		if (!neg) {
			if (big_cmp(&m, &p) >= 0) {
				big_sub(&m, &p);
			} else {
				Big t = p;
				big_sub(&t, &m);
				m = t;
				neg = 1;
			}
		} else {
			big_add(&m, &p);
		}
		round500(&m, &s);
	}
	// 16 decimals, half up: digits above s - 16, plus one when digit s - 17 is 5 or more
	int round_up = (s - 17 < m.len && m.d[s - 17] >= 5);
	big_shr(&m, s - 16);
	if (round_up) {
		Big one;
		big_set(&one, 1);
		big_add(&m, &one);
	}
	int len = 0;
	if (neg && m.len > 0) out[len++] = '-';
	int total = m.len > 17 ? m.len : 17;
	for (int i = total - 1; i >= 0; i--) {
		out[len++] = (char)('0' + (i < m.len ? m.d[i] : 0));
		if (i == 16) out[len++] = '.';
	}
	out[len] = 0;
}

static void chaoticBankSociety(void) {
	char out[700];
	balance(25, out);
	printf("Bank balance after 25 years =  %s\n\n", out);
	for (int year = 200; year <= 255; year += 5) {
		balance(year, out);
		printf("%d -> %s\n", year, out);
	}
	printf("\n");
}

static void siegfriedRump(void) {
	// 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4: 333.75 b^6 = 1335 (b/4) b^5, 5.5 b^8 = 11 (b/2) b^7
	// pos = 333.75 b^6 + 11 a^4 b^2 + 5.5 b^8, neg = a^2 (b^6 + 121 b^4 + 2); pos - neg = -2 here
	long a = 77617, b = 33096;
	Big pos, t, neg;
	big_set(&pos, 1335 * (b / 4));
	for (int i = 0; i < 5; i++) big_mul_small(&pos, b);
	big_set(&t, 11 * (b / 2));
	for (int i = 0; i < 7; i++) big_mul_small(&t, b);
	big_add(&pos, &t);
	big_set(&t, 11);
	for (int i = 0; i < 4; i++) big_mul_small(&t, a);
	for (int i = 0; i < 2; i++) big_mul_small(&t, b);
	big_add(&pos, &t);
	big_set(&neg, 1);  // b^6
	for (int i = 0; i < 6; i++) big_mul_small(&neg, b);
	big_set(&t, 121);
	for (int i = 0; i < 4; i++) big_mul_small(&t, b);
	big_add(&neg, &t);
	big_set(&t, 2);
	big_add(&neg, &t);
	big_mul_small(&neg, a);
	big_mul_small(&neg, a);
	// r = neg - pos, so the integer clauses sum to -r and f = -r + a / (2b) = (a - r 2b) / (2b)
	big_sub(&neg, &pos);
	big_mul_small(&neg, 2 * b);
	Big av, den;
	big_set(&av, a);
	big_set(&den, 2 * b);
	char out[64];
	if (big_cmp(&neg, &av) >= 0) {
		big_sub(&neg, &av);
		div16(&neg, &den, out);
		printf("rump(77617, 33096) =  -%s\n", out);
	} else {
		big_sub(&av, &neg);
		div16(&av, &den, out);
		printf("rump(77617, 33096) =  %s\n", out);
	}
}

int main(void) {
	pathologicalSeries();
	chaoticBankSociety();
	siegfriedRump();
	return 0;
}
