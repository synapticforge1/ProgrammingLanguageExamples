// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Transliterated from main_swift.swift (Rosetta Code has no C3 solution); C3's std::math::bigint is not used, a small 256-bit unsigned integer (eight 32-bit limbs; 7^73 needs 205 bits) stands in. Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

const int LIMBS = 8;

// little-endian 32-bit limbs
struct Big
{
	uint[LIMBS] w;
}

fn Big big_from(uint v)
{
	Big r;
	r.w[0] = v;
	return r;
}

fn int big_cmp(Big a, Big b)
{
	for (int i = LIMBS - 1; i >= 0; i--)
	{
		if (a.w[i] != b.w[i])
		{
			return a.w[i] < b.w[i] ? -1 : 1;
		}
	}
	return 0;
}

fn Big big_add(Big a, Big b)
{
	Big r;
	ulong carry = 0;
	for (int i = 0; i < LIMBS; i++)
	{
		ulong s = (ulong)a.w[i] + (ulong)b.w[i] + carry;
		r.w[i] = (uint)(s & 0xFFFFFFFF);
		carry = s >> 32;
	}
	return r;
}

// a - b, for a >= b
fn Big big_sub(Big a, Big b)
{
	Big r;
	long borrow = 0;
	for (int i = 0; i < LIMBS; i++)
	{
		long d = (long)a.w[i] - (long)b.w[i] - borrow;
		borrow = d < 0 ? 1 : 0;
		if (d < 0)
		{
			d += 4294967296;
		}
		r.w[i] = (uint)d;
	}
	return r;
}

fn Big big_shl2(Big a)
{
	Big r;
	uint carry = 0;
	for (int i = 0; i < LIMBS; i++)
	{
		r.w[i] = (a.w[i] << 2) | carry;
		carry = a.w[i] >> 30;
	}
	return r;
}

fn Big big_shr(Big a, int k)
{
	Big r;
	for (int i = 0; i < LIMBS; i++)
	{
		uint hi = i + 1 < LIMBS ? a.w[i + 1] : 0;
		r.w[i] = (a.w[i] >> k) | (hi << (32 - k));
	}
	return r;
}

fn Big big_times(Big a, uint m)
{
	Big r;
	ulong carry = 0;
	for (int i = 0; i < LIMBS; i++)
	{
		ulong p = (ulong)a.w[i] * (ulong)m + carry;
		r.w[i] = (uint)(p & 0xFFFFFFFF);
		carry = p >> 32;
	}
	return r;
}

// divides a in place and returns the remainder
fn uint big_divmod(Big* a, uint d)
{
	ulong rem = 0;
	for (int i = LIMBS - 1; i >= 0; i--)
	{
		ulong cur = (rem << 32) | (ulong)a.w[i];
		a.w[i] = (uint)(cur / d);
		rem = cur % d;
	}
	return (uint)rem;
}

fn Big isqrt(Big num)
{
	Big x = num;
	Big one = big_from(1);
	Big q = one;
	while (big_cmp(q, x) <= 0)
	{
		q = big_shl2(q);
	}
	Big r = big_from(0);
	while (big_cmp(q, one) > 0)
	{
		q = big_shr(q, 2);
		Big s = big_add(r, q);           // t = x - r - q
		bool ok = big_cmp(x, s) >= 0;    // t >= 0
		r = big_shr(r, 1);
		if (ok)
		{
			x = big_sub(x, s);
			r = big_add(r, q);
		}
	}
	return r;
}

// decimal text with commas, right-aligned in width columns
fn String commatize(Big num, int width)
{
	Big n = num;
	Big zero = big_from(0);
	char[100] digits;
	int count = 0;
	do
	{
		digits[count++] = (char)(48 + big_divmod(&n, 10));
	}
	while (big_cmp(n, zero) != 0);
	DString o = dstring::temp();
	int len = count + (count - 1) / 3;
	for (int i = len; i < width; i++)
	{
		o.append_char(' ');
	}
	for (int i = count - 1; i >= 0; i--)
	{
		o.append_char(digits[i]);
		if (i > 0 && i % 3 == 0)
		{
			o.append_char(',');
		}
	}
	return o.str_view();
}

fn void main()
{
	io::printn("The integer square root of integers from 0 to 65 are:");
	for (int n = 0; n <= 65; n++)
	{
		io::printf("%d ", isqrt(big_from((uint)n)).w[0]);
	}
	io::printn("");

	io::printn("\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:");
	io::printn("power                                    7 ^ power                                                 integer square root");
	io::printn("----- --------------------------------------------------------------------------------- -----------------------------------------");
	Big p = big_from(7);
	for (int n = 1; n <= 73; n += 2)
	{
		String a = commatize(p, 84);
		String b = commatize(isqrt(p), 41);
		io::printfn("%2d %s   %s", n, a, b);
		p = big_times(p, 49);
	}
}
