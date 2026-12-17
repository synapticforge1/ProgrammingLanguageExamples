// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 zero-initialises variables; an "any" is a typed pointer whose null state is the testable "undefined".
import std::io;

any name;

fn void check(String which)
{
	if (name == null)
	{
		io::printfn("name is undefined at %s check", which);
	}
}

fn void main()
{
	check("first");
	String s = "Chocolate";
	name = &s;
	check("second");
	name = null;
	check("third");
	int n = 42;
	name = &n;
	check("fourth");
	io::printn("Done");
}
