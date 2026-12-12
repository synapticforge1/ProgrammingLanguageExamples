// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;

fn int main()
{
	char[]? data = file::load_temp("rsc/unixdict.txt");
	if (catch data) return 1;

	int[26] frequency;
	foreach (ch : data)
	{
		if (ch >= 'a' && ch <= 'z')
		{
			frequency[ch - 'a']++;
		}
		else if (ch >= 'A' && ch <= 'Z')
		{
			frequency[ch - 'A']++;
		}
	}

	for (int i = 0; i < 26; i++)
	{
		io::printfn("%c=%d", (char)('a' + i), frequency[i]);
	}
	return 0;
}
