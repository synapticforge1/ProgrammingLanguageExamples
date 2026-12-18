// Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;

fn int main()
{
	char[]? data = file::load_temp("rsc/input.txt");
	if (catch data)
	{
		io::printn("An error occurred: can not read rsc/input.txt");
		return 0;
	}

	// One UTF-8 character at a time: a lead byte says how many bytes follow.
	usz i = 0;
	while (i < data.len)
	{
		char lead = data[i];
		usz n = 1;
		if (lead >= 0xF0)
		{
			n = 4;
		}
		else if (lead >= 0xE0)
		{
			n = 3;
		}
		else if (lead >= 0xC0)
		{
			n = 2;
		}
		if (i + n > data.len) n = data.len - i;
		io::printn((String)data[i:n]);
		i += n;
	}
	return 0;
}
