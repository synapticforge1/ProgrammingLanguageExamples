// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int main()
{
	String[9] haystack = { "Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo" };
	String[2] needles = { "Washington", "Bush" };
	foreach (needle : needles)
	{
		int idx = -1;
		foreach (i, h : haystack)
		{
			if (h == needle)
			{
				idx = (int)i;
				break;
			}
		}
		if (idx < 0)
		{
			io::printfn("%s is not in haystack", needle);
		}
		else
		{
			io::printfn("%d %s", idx, needle);
		}
	}
	return 0;
}
