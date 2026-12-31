// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;
import std::io::file;

const String ALPHA = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

fn int main()
{
	char[]? data = file::load_temp("rsc/favicon.ico");
	if (catch data) return 1;

	DString out;
	out.tinit();
	for (usz i = 0; i < data.len; i += 3)
	{
		usz n = data.len - i;
		if (n > 3) n = 3;
		uint u = (uint)data[i] << 16;
		if (n > 1) u |= (uint)data[i + 1] << 8;
		if (n > 2) u |= (uint)data[i + 2];
		out.append_char(ALPHA[u >> 18]);
		out.append_char(ALPHA[(u >> 12) & 63]);
		out.append_char(n < 2 ? '=' : ALPHA[(u >> 6) & 63]);
		out.append_char(n < 3 ? '=' : ALPHA[u & 63]);
	}
	io::printn(out.str_view());
	return 0;
}
