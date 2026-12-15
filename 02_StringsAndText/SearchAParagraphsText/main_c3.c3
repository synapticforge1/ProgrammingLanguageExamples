// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;

fn void main()
{
	char[] data = file::load_temp("rsc/Traceback.txt")!!;
	String text = (String)data;

	foreach (p : text.tsplit("\n\n"))
	{
		if (p.contains("SystemError"))
		{
			String header = "Traceback (most recent call last):";
			if (try index = p.index_of(header))
			{
				io::printn(p[index..]);
				io::printn("----------------");
			}
		}
	}
}
