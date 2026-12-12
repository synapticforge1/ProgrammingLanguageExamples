// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Transliterated from main_c.c (Rosetta Code has no C3 solution), using C3's std::hash::sha1. Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;
import std::hash::sha1;

fn int main()
{
	String input = "Ars longa, vita brevis";
	char[20] digest = sha1::hash(input);
	foreach (b : digest)
	{
		io::printf("%02x", b);
	}
	io::printn("");
	return 0;
}
