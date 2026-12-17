// Rosetta Code: Null object - https://rosettacode.org/wiki/Null_object
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void main()
{
	char* x = null;
	if (x == null)
	{
		io::printn("x is None");
	}
	else
	{
		io::printn("x is not None");
	}
}
