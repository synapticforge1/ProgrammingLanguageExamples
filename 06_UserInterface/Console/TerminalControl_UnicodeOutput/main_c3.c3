// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
import std::io;
import std::os::env;

fn void main()
{
	String loc = "";
	String[] names = { "LC_ALL", "LC_CTYPE", "LANG" };
	foreach (name : names)
	{
		String? v = env::tget_var(name);
		if (try v && v.len > 0)
		{
			loc = v;
			break;
		}
	}
	bool found = false;
	for (usz i = 0; i + 3 <= loc.len; i++)
	{
		if ((loc[i] | 0x20) == 'u' && (loc[i + 1] | 0x20) == 't' && (loc[i + 2] | 0x20) == 'f') found = true;
	}
	if (!found) io::eprintn("Unicode support is not announced by the locale.");
	io::printn("\u25b3");
}
