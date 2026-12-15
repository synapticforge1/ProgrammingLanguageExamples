// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module rosettacode;

import std::io;

fn int main(String[] args)
{
	// the UTF-8 bytes of U+00C3 are 0xC3 0x83, both above 126, kept by the controls-only scan, stripped by the second
	String s = "\x08a\x00b\n\rc\x0cd\u00c3";
	DString ctl;
	DString out;
	foreach (c : s)
	{
		if (c > 31 && c != 127) ctl.append(c);
		if (c > 31 && c < 127) out.append(c);
	}
	io::printn(ctl.str_view());
	io::printn(out.str_view());
	return 0;
}
