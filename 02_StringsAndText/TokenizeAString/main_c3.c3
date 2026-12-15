// Rosetta Code: Tokenize a string - https://rosettacode.org/wiki/Tokenize_a_string
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module rosettacode;

import std::io;

fn int main(String[] args)
{
	String[] tokens = "Hello,How,Are,You,Today".tsplit(",");
	foreach (i, t : tokens)
	{
		if (i > 0) io::print(".");
		io::print(t);
	}
	io::printn("");
	return 0;
}
