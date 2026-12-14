// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

fn String encode(String s)
{
	DString out;
	out.tinit();
	String hex = "0123456789ABCDEF";
	foreach (c : s)
	{
		bool alnum = (c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z');
		if (alnum)
		{
			out.append_char(c);
		}
		else
		{
			out.append_char('%');
			out.append_char(hex[c >> 4]);
			out.append_char(hex[c & 15]);
		}
	}
	return out.str_view();
}

fn void main()
{
	io::printn(encode("http://foo bar/"));
	io::printn(encode("Hello, World! ~-._*'()+ é€"));
}
