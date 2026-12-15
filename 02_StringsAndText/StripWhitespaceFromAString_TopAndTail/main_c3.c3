// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module rosettacode;

import std::io;

fn bool is_ws(char c)
{
	return c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == 0x0B || c == 0x0C;
}

fn String ltrim(String s)
{
	usz i = 0;
	while (i < s.len && is_ws(s[i])) i++;
	return s[i..];
}

fn String rtrim(String s)
{
	usz n = s.len;
	while (n > 0 && is_ws(s[n - 1])) n--;
	return s[:n];
}

fn void show(String s)
{
	io::print("'");
	foreach (c : s)
	{
		if (c == '\t') { io::print("\\t"); }
		else if (c == '\r') { io::print("\\r"); }
		else if (c == '\n') { io::print("\\n"); }
		else { io::printf("%c", c); }
	}
	io::printn("'");
}

fn int main(String[] args)
{
	String s = " \t \r \n String with spaces  \t  \r  \n  ";
	show(s);
	show(ltrim(s));
	show(rtrim(s));
	show(ltrim(rtrim(s)));
	return 0;
}
