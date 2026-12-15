// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module rosettacode;

import std::io;

fn int main(String[] args)
{
	String[] words = { "knights", "socks", "brooms" };
	foreach (s : words)
	{
		// strip first character, strip last character, strip both
		io::printfn("['%s', '%s', '%s']", s[1..], s[0..s.len - 2], s[1..s.len - 2]);
	}
	return 0;
}
