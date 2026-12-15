// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module rosettacode;

import std::io;

fn int main(String[] args)
{
	String[] strings = { "Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢" };
	foreach (s : strings)
	{
		// count code points: every byte except UTF-8 continuation bytes (10xxxxxx) starts one
		int chars = 0;
		foreach (c : s)
		{
			if ((c & 0xC0) != 0x80) chars++;
		}
		io::printfn("%s: %d bytes, %d characters", s, s.len, chars);
	}
	return 0;
}
