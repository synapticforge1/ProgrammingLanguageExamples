// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The big integer is hand-written (see the note at Big): limbs in base 1e14,
// lin() computes a*ma + b*mb + c0 in one pass, and divq() finds the always small quotient from the top limbs.
// The top limb carries the sign, because r is negative at times. The test 4q + r - t < n t is written 4q + r < (n + 1) t, so cmp()
// only sees values that are not negative.
module pi;
import std::io;

const int CAP = 900;
const long BASE = 100000000000000;

// Note (C3 0.8.7): std::math::bigint is fixed at 8192 bits and these numbers reach about 37000, so Big replaces it.
struct Big
{
	long[CAP] d;
	int n;
}

fn void set(Big* x, long v)
{
	x.d[0] = v;
	x.n = v == 0 ? 0 : 1;
}

// dst = a*ma + b*mb + c0 (dst may be a or b); returns -1 when the result is below zero, else 0
fn long lin(Big* dst, Big* a, long ma, Big* b, long mb, long c0)
{
	int an = a.n;
	int bn = b.n;
	int len = an > bn ? an : bn;
	long carry = c0;
	for (int i = 0; i < len; i++)
	{
		long v = carry;
		if (i < an) v += a.d[i] * ma;
		if (i < bn) v += b.d[i] * mb;
		long c = v / BASE;
		long m = v % BASE;
		if (m < 0)
		{
			m += BASE;
			c--;
		}
		dst.d[i] = m;
		carry = c;
	}
	if (carry != 0)
	{
		dst.d[len] = carry;
		len++;
	}
	// a negative carry is a signed top limb; fold a top limb of -1 into the one below
	while (len > 1 && dst.d[len - 1] == -1)
	{
		dst.d[len - 2] -= BASE;
		len--;
	}
	while (len > 0 && dst.d[len - 1] == 0) len--;
	dst.n = len;
	return len > 0 && dst.d[len - 1] < 0 ? -1 : 0;
}

fn int cmp(Big* a, Big* b)
{
	if (a.n != b.n) return a.n < b.n ? -1 : 1;
	for (int i = a.n - 1; i >= 0; i--)
	{
		if (a.d[i] != b.d[i]) return a.d[i] < b.d[i] ? -1 : 1;
	}
	return 0;
}

fn double top(Big* a)
{
	double x = 0;
	for (int j = 1; j <= 3; j++)
	{
		x = x * 1e14;
		if (a.n - j >= 0) x += (double)a.d[a.n - j];
	}
	return x;
}

// floor(a / b) for a small quotient: estimate from the top limbs, then correct against a - qh*b
fn long divq(Big* a, Big* b, Big* rem)
{
	if (a.n == 0) return 0;
	double ratio = top(a) / top(b);
	int e = a.n - b.n;
	while (e > 0)
	{
		ratio *= 1e14;
		e--;
	}
	while (e < 0)
	{
		ratio /= 1e14;
		e++;
	}
	long qh = (long)ratio;
	while (true)
	{
		long c = lin(rem, a, 1, b, -qh, 0);
		if (c < 0)
		{
			qh--;
			continue;
		}
		if (cmp(rem, b) >= 0)
		{
			qh++;
			continue;
		}
		return qh;
	}
}

fn void main()
{
	Big q, r, t, a, b, nr, rem;
	set(&q, 1);
	set(&r, 0);
	set(&t, 1);
	long k = 1;
	long n = 3;
	long l = 3;
	int count = 0;
	while (count < 1000)
	{
		lin(&a, &q, 4, &r, 1, 0);
		lin(&b, &t, n + 1, &t, 0, 0);
		if (cmp(&a, &b) < 0)
		{
			io::printf("%d", n);
			count++;
			if (count % 40 == 0) io::printn("");
			lin(&a, &q, 30, &r, 10, 0);
			long quo = divq(&a, &t, &rem);
			lin(&r, &r, 10, &t, -10 * n, 0);
			lin(&q, &q, 10, &q, 0, 0);
			n = quo - 10 * n;
		}
		else
		{
			lin(&nr, &q, 2 * l, &r, l, 0);
			lin(&a, &q, 7 * k, &r, l, 2);
			lin(&t, &t, l, &t, 0, 0);
			long nn = divq(&a, &t, &rem);
			lin(&q, &q, k, &q, 0, 0);
			r = nr;
			l += 2;
			k += 1;
			n = nn;
		}
	}
}
