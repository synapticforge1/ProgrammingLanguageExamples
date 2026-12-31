// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The shared output has 50 decimals, so the fraction is held exactly as P/Q in a small big-number type (128 limbs of 9 decimal digits): backward loop P, Q = b*Q, a*Q + P (temp = b / (a + temp)), then the 50 digits by long division with repeated subtraction, rounded half to even.
module main;
import std::io;

const int N = 128;
const long BASE = 1000000000;

struct Big { long[128] d; }
struct Frac { long a; long b; }

fn Big from_int(long v)
{
	Big r;
	r.d[0] = v;
	return r;
}

fn Big mul_small(Big x, long k)
{
	Big r;
	long c = 0;
	for (int i = 0; i < N; i++)
	{
		long v = x.d[i] * k + c;
		r.d[i] = v % BASE;
		c = v / BASE;
	}
	return r;
}

fn Big add(Big x, Big y)
{
	Big r;
	long c = 0;
	for (int i = 0; i < N; i++)
	{
		long v = x.d[i] + y.d[i] + c;
		r.d[i] = v % BASE;
		c = v / BASE;
	}
	return r;
}

fn int cmp(Big x, Big y)
{
	for (int i = N - 1; i >= 0; i--)
	{
		if (x.d[i] != y.d[i])
		{
			return x.d[i] < y.d[i] ? -1 : 1;
		}
	}
	return 0;
}

fn void sub(Big* x, Big y)
{
	long borrow = 0;
	for (int i = 0; i < N; i++)
	{
		long v = x.d[i] - y.d[i] - borrow;
		if (v < 0)
		{
			v += BASE;
			borrow = 1;
		}
		else
		{
			borrow = 0;
		}
		x.d[i] = v;
	}
}

fn Frac sqrt2(int n)
{
	long a = (long)(n > 0 ? 2 : 1);
	return { a, 1 };
}

fn Frac napier(int n)
{
	long a = (long)(n > 0 ? n : 2);
	long b = (long)(n > 1 ? n - 1 : 1);
	return { a, b };
}

fn Frac pi(int n)
{
	long a = (long)(n > 0 ? 6 : 3);
	long m = (long)(2 * n - 1);
	long b = m * m;
	return { a, b };
}

alias CoefFn = fn Frac(int);

fn void calc(String name, CoefFn f, int n)
{
	Big p = from_int(0);
	Big q = from_int(1);
	for (int ni = n; ni >= 1; ni--)
	{
		Frac c = f(ni);
		Big np = mul_small(q, c.b);
		q = add(mul_small(q, c.a), p);
		p = np;
	}
	Big r = add(mul_small(q, f(0).a), p);
	int[51] digits;
	for (int k = 0; k < 51; k++)
	{
		if (k > 0)
		{
			r = mul_small(r, 10);
		}
		int dg = 0;
		while (cmp(r, q) >= 0)
		{
			sub(&r, q);
			dg++;
		}
		digits[k] = dg;
	}
	int c = cmp(mul_small(r, 2), q);
	if (c > 0 || (c == 0 && digits[50] % 2 == 1))
	{
		for (int k = 50; k >= 0; k--)
		{
			digits[k]++;
			if (digits[k] < 10)
			{
				break;
			}
			digits[k] = 0;
		}
	}
	io::printf("%s%d.", name, digits[0]);
	for (int k = 1; k < 51; k++)
	{
		io::printf("%d", digits[k]);
	}
	io::printn("");
}

fn void main()
{
	calc("sqrt(2) ~ ", &sqrt2, 200);
	calc("e       ~ ", &napier, 200);
	calc("pi      ~ ", &pi, 200);
}
