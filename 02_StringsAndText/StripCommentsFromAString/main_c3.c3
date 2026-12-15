// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn String remove_comments(String line, String sep)
{
	foreach (c : sep)
	{
		if (try i = line.index_of_char(c))
		{
			line = line[:i];
		}
	}
	return line.trim();
}

fn void main()
{
	io::printn(remove_comments("apples ; pears # and bananas", ";#"));
	io::printn(remove_comments("apples ; pears # and bananas", "!"));
}
