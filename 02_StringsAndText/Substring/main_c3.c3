// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module rosettacode;

import std::io;

fn int main(String[] args)
{
	String s = "abcdefgh";
	int n = 2;
	int m = 3;
	// starting from n=2 characters in and m=3 in length;
	io::printn(s[n - 1:m]);
	// starting from n characters in, up to the end of the string;
	io::printn(s[n - 1..]);
	// whole string minus last character;
	io::printn(s[:s.len - 1]);
	// starting from a known character 'd' within the string and of m length;
	usz indx = (usz)s.index_of_char('d')!!;
	io::printn(s[indx:m]);
	// starting from a known substring "cd" within the string and of m length.
	indx = (usz)s.index_of("cd")!!;
	io::printn(s[indx:m]);
	return 0;
}
