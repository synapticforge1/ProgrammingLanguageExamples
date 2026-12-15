// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module rosettacode;

import std::io;

fn int main(String[] args)
{
	String u = "abcdé";
	// decode the last UTF-8 sequence: step back over continuation bytes (10xxxxxx)
	usz i = u.len - 1;
	while ((u[i] & 0xC0) == 0x80) i--;
	int lead = u[i];
	int n = (int)(u.len - i);
	int cp = lead;
	if (n == 2) cp = lead & 0x1F;
	if (n == 3) cp = lead & 0x0F;
	if (n == 4) cp = lead & 0x07;
	for (usz j = i + 1; j < u.len; j++) cp = (cp << 6) | (u[j] & 0x3F);
	io::printfn("%d", cp);
	return 0;
}
