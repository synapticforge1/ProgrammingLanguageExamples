// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).
import std::io;

const int CAP = 1200;
const String E = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351";

// unsigned big integer: decimal digits, least significant first, no leading zeros (len 0 is zero)
struct Big
{
	int len;
	char[CAP] d;
}

fn Big big_of(long v0)
{
	Big a;
	long v = v0;
	while (v > 0)
	{
		a.d[a.len] = (char)(v % 10);
		a.len++;
		v /= 10;
	}
	return a;
}

fn void Big.trim(Big* a)
{
	while (a.len > 0 && a.d[a.len - 1] == 0) a.len--;
}

fn Big big_from_str(char[] s)
{
	Big a;
	int n = (int)s.len;
	a.len = n;
	for (int i = 0; i < n; i++) a.d[i] = s[n - 1 - i] - '0';
	a.trim();
	return a;
}

fn Big big_pow10(int s)
{
	Big a;
	a.len = s + 1;
	a.d[s] = 1;
	return a;
}

fn void Big.mul_small(Big* a, long k)
{
	long carry = 0;
	for (int i = 0; i < a.len; i++)
	{
		long v = (long)a.d[i] * k + carry;
		a.d[i] = (char)(v % 10);
		carry = v / 10;
	}
	while (carry > 0)
	{
		a.d[a.len] = (char)(carry % 10);
		a.len++;
		carry /= 10;
	}
}

fn int Big.cmp(Big* a, Big* b)
{
	if (a.len != b.len) return a.len < b.len ? -1 : 1;
	for (int i = a.len - 1; i >= 0; i--)
	{
		if (a.d[i] != b.d[i]) return a.d[i] < b.d[i] ? -1 : 1;
	}
	return 0;
}

fn void Big.add(Big* a, Big* b)
{
	int n = a.len > b.len ? a.len : b.len;
	int carry = 0;
	for (int i = 0; i < n; i++)
	{
		int v = (i < a.len ? (int)a.d[i] : 0) + (i < b.len ? (int)b.d[i] : 0) + carry;
		a.d[i] = (char)(v % 10);
		carry = v / 10;
	}
	a.len = n;
	if (carry != 0)
	{
		a.d[a.len] = (char)carry;
		a.len++;
	}
}

// a -= b, requires a >= b
fn void Big.sub(Big* a, Big* b)
{
	int borrow = 0;
	for (int i = 0; i < a.len; i++)
	{
		int v = (int)a.d[i] - (i < b.len ? (int)b.d[i] : 0) - borrow;
		borrow = v < 0 ? 1 : 0;
		a.d[i] = (char)(v < 0 ? v + 10 : v);
	}
	a.trim();
}

// drops the k lowest digits
fn void Big.shr(Big* a, int k)
{
	if (k >= a.len)
	{
		a.len = 0;
		return;
	}
	for (int i = 0; i < a.len - k; i++) a.d[i] = a.d[i + k];
	for (int i = a.len - k; i < a.len; i++) a.d[i] = 0;
	a.len -= k;
}

// num / den with 16 decimals, half up (num, den > 0), written to out; returns its length
fn int div16(Big* num, Big* den, char[] out)
{
	Big r = *num;
	int q0 = 0;
	while (r.cmp(den) >= 0)
	{
		r.sub(den);
		q0++;
	}
	int[17] f;
	for (int i = 0; i < 17; i++)
	{
		r.mul_small(10);
		int dg = 0;
		while (r.cmp(den) >= 0)
		{
			r.sub(den);
			dg++;
		}
		f[i] = dg;
	}
	if (f[16] >= 5)
	{
		int i = 15;
		while (i >= 0 && f[i] == 9)
		{
			f[i] = 0;
			i--;
		}
		if (i >= 0)
		{
			f[i]++;
		}
		else
		{
			q0++;
		}
	}
	int n = 0;
	char[8] head;
	int hl = 0;
	int qq = q0;
	if (qq == 0)
	{
		head[hl] = '0';
		hl++;
	}
	while (qq > 0)
	{
		head[hl] = (char)('0' + qq % 10);
		hl++;
		qq /= 10;
	}
	while (hl > 0)
	{
		hl--;
		out[n] = head[hl];
		n++;
	}
	out[n] = '.';
	n++;
	for (int i = 0; i < 16; i++)
	{
		out[n] = (char)('0' + f[i]);
		n++;
	}
	return n;
}

Big[101] m;

fn void pathological_series()
{
	// v(n) = M(n) / M(n-1) with M(k+1) = 111 M(k) - 1130 M(k-1) + 3000 M(k-2): the same sequence, in exact integers
	// (M(k) = -N(k) for k >= 2, where N(0) = 1, N(1) = 2, N(2) = -8; M(2), M(3), M(4) = 8, 148, 1388)
	m[2] = big_of(8);
	m[3] = big_of(148);
	m[4] = big_of(1388);
	for (int k = 4; k < 100; k++)
	{
		Big t = m[k - 2];
		t.mul_small(3000);
		m[k + 1] = m[k];
		m[k + 1].mul_small(111);
		m[k + 1].add(&t);
		t = m[k - 1];
		t.mul_small(1130);
		m[k + 1].sub(&t);
	}
	int[10] shown = { 3, 4, 5, 6, 7, 8, 20, 30, 50, 100 };
	char[64] out;
	foreach (n : shown)
	{
		int len = div16(&m[n], &m[n - 1], &out);
		io::printfn("%4d -> %s", n, (String)out[:len]);
	}
	io::printn("");
}

// value = m / 10^s, rounded to 500 significant digits, half to even
fn void round500(Big* mm, int* s)
{
	if (mm.len <= 500) return;
	int k = mm.len - 500;
	int c;
	if (mm.d[k - 1] != 5)
	{
		c = mm.d[k - 1] > 5 ? 1 : -1;
	}
	else
	{
		c = 0;
		for (int i = 0; i < k - 1; i++)
		{
			if (mm.d[i] != 0) c = 1;
		}
	}
	mm.shr(k);
	*s -= k;
	if (c > 0 || (c == 0 && (mm.d[0] & 1) == 1))
	{
		Big one = big_of(1);
		mm.add(&one);
		if (mm.len > 500)
		{
			mm.shr(1);
			*s -= 1;
		}
	}
}

// the balance after the given years as 16-decimal text; returns its length
fn int balance(int years, char[] out)
{
	char[600] digits;
	int n = 0;
	foreach (ch : E)
	{
		if (ch != '.')
		{
			digits[n] = ch;
			n++;
		}
	}
	int s = n - 1;
	bool neg = false;
	Big mm = big_from_str(digits[:n]);
	Big p = big_pow10(s);
	mm.sub(&p);
	round500(&mm, &s);
	for (int year = 1; year <= years; year++)
	{
		mm.mul_small(year);
		round500(&mm, &s);
		p = big_pow10(s);
		if (!neg)
		{
			if (mm.cmp(&p) >= 0)
			{
				mm.sub(&p);
			}
			else
			{
				p.sub(&mm);
				mm = p;
				neg = true;
			}
		}
		else
		{
			mm.add(&p);
		}
		round500(&mm, &s);
	}
	// 16 decimals, half up: digits above s - 16, plus one when digit s - 17 is 5 or more
	bool round_up = (s - 17 < mm.len && mm.d[s - 17] >= 5);
	mm.shr(s - 16);
	if (round_up)
	{
		Big one = big_of(1);
		mm.add(&one);
	}
	int len = 0;
	if (neg && mm.len > 0)
	{
		out[len] = '-';
		len++;
	}
	int total = mm.len > 17 ? mm.len : 17;
	for (int i = total - 1; i >= 0; i--)
	{
		out[len] = (char)('0' + (i < mm.len ? mm.d[i] : 0));
		len++;
		if (i == 16)
		{
			out[len] = '.';
			len++;
		}
	}
	return len;
}

fn void chaotic_bank_society()
{
	char[700] out;
	int len = balance(25, &out);
	io::printfn("Bank balance after 25 years =  %s", (String)out[:len]);
	io::printn("");
	for (int year = 200; year <= 255; year += 5)
	{
		len = balance(year, &out);
		io::printfn("%d -> %s", year, (String)out[:len]);
	}
	io::printn("");
}

fn void siegfried_rump()
{
	// 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4: 333.75 b^6 = 1335 (b/4) b^5, 5.5 b^8 = 11 (b/2) b^7
	// pos = 333.75 b^6 + 11 a^4 b^2 + 5.5 b^8, neg = a^2 (b^6 + 121 b^4 + 2); pos - neg = -2 here
	long a = 77617;
	long b = 33096;
	Big pos = big_of(1335 * (b / 4));
	for (int i = 0; i < 5; i++) pos.mul_small(b);
	Big t = big_of(11 * (b / 2));
	for (int i = 0; i < 7; i++) t.mul_small(b);
	pos.add(&t);
	t = big_of(11);
	for (int i = 0; i < 4; i++) t.mul_small(a);
	for (int i = 0; i < 2; i++) t.mul_small(b);
	pos.add(&t);
	Big neg = big_of(1); // b^6
	for (int i = 0; i < 6; i++) neg.mul_small(b);
	t = big_of(121);
	for (int i = 0; i < 4; i++) t.mul_small(b);
	neg.add(&t);
	t = big_of(2);
	neg.add(&t);
	neg.mul_small(a);
	neg.mul_small(a);
	// r = neg - pos, so the integer clauses sum to -r and f = -r + a / (2b) = (a - r 2b) / (2b)
	neg.sub(&pos);
	neg.mul_small(2 * b);
	Big av = big_of(a);
	Big den = big_of(2 * b);
	char[64] out;
	if (neg.cmp(&av) >= 0)
	{
		neg.sub(&av);
		int len = div16(&neg, &den, &out);
		io::printfn("rump(77617, 33096) =  -%s", (String)out[:len]);
	}
	else
	{
		av.sub(&neg);
		int len = div16(&av, &den, &out);
		io::printfn("rump(77617, 33096) =  %s", (String)out[:len]);
	}
}

fn void main()
{
	pathological_series();
	chaotic_bank_society();
	siegfried_rump();
}
