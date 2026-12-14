// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int to_seq(ulong x, char* out)
{
	int i;
	for (i = 9; i > 0; i--)
	{
		if (x & (127UL << (i * 7))) break;
	}
	for (int j = 0; j <= i; j++)
	{
		out[j] = (char)(((x >> ((i - j) * 7)) & 127) | 128);
	}
	out[i] ^= 128;
	return i + 1;
}

fn ulong from_seq(char* seq)
{
	ulong r = 0;
	int k = 0;
	do
	{
		r = (r << 7) | (ulong)(seq[k] & 127);
	}
	while (seq[k++] & 128);
	return r;
}

// Printing for the shared output: octets as groups of eight bits joined by '_'.
fn void put_octet(DString* s, uint b, bool first)
{
	if (!first) s.append_char('_');
	for (int k = 7; k >= 0; k--) s.append_char(((b >> k) & 1) ? '1' : '0');
}

fn void pad_to(DString* s, usz width)
{
	usz len = (usz)s.len();
	for (usz i = len; i < width; i++) io::print(" ");
	io::print(s.str_view());
}

fn void main()
{
	char[10] s;
	ulong[10] xs = { 254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff };
	foreach (x : xs)
	{
		int n = to_seq(x, &s);

		DString b;
		b.tinit();
		int bn = 1;
		while (bn < 8 && (x >> (8 * bn)) != 0) bn++;
		for (int i = bn - 1; i >= 0; i--) put_octet(&b, (uint)((x >> (8 * i)) & 255), i == bn - 1);

		// Most significant group first, continuation flag set on all but the first octet.
		DString v;
		v.tinit();
		for (int i = 0; i < n; i++) put_octet(&v, (s[i] & 127) | (i > 0 ? 128 : 0), i == 0);

		DString d;
		d.tinit();
		d.appendf("%d", x);
		DString r;
		r.tinit();
		r.appendf("%d", from_seq(&s));

		io::print("int: ");
		pad_to(&d, 7);
		io::print(" bin: ");
		pad_to(&b, 26);
		io::print(" vlq: ");
		pad_to(&v, 35);
		io::print(" vlq->int: ");
		pad_to(&r, 7);
		io::print("\n");
	}
}
