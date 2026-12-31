// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Transliterated from main_py.py (Rosetta Code has no C3 solution); C3's std::math::bigint is fixed at 8192 bits, so the power uses a small digit-array integer (base 10^9 limbs). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

const uint BASE = 1000000000;

// little-endian base-10^9 limbs
struct Big
{
	uint[] d;
	int n;
}

fn Big square(Big a)
{
	uint[] r = mem::new_array(uint, (usz)a.n * 2);
	for (int i = 0; i < a.n; i++)
	{
		ulong carry = 0;
		for (int j = 0; j < a.n; j++)
		{
			ulong cur = (ulong)r[i + j] + (ulong)a.d[i] * (ulong)a.d[j] + carry;
			r[i + j] = (uint)(cur % BASE);
			carry = cur / BASE;
		}
		r[i + a.n] = (uint)carry;
	}
	int n = a.n * 2;
	while (n > 1 && r[n - 1] == 0) n--;
	free(a.d);
	return { r, n };
}

fn void main()
{
	uint[] first = mem::new_array(uint, 1);
	first[0] = 5;
	Big a = { first, 1 };
	for (int i = 0; i < 18; i++) a = square(a);   // 5^(2^18) = 5^(4^(3^2))
	DString s = dstring::temp();
	s.appendf("%d", a.d[a.n - 1]);
	for (int i = a.n - 2; i >= 0; i--) s.appendf("%09d", a.d[i]);
	String str = s.str_view();
	io::printfn("5**4**3**2 = %s...%s and has %d digits", str[:20], str[str.len - 20..], str.len);
}
