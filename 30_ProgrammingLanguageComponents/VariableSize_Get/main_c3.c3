// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3's @sizeof() is a property of a value, so each size is taken from a variable.
import std::io;

fn void main()
{
	int i = 1;
	char c = 'a';
	short s = 2;
	long l = 3;
	float f = 1.5f;
	double d = 2.5;
	usz u = 4;
	int[13] arr;
	io::printfn("An int contains %d bytes.", @sizeof(i));
	io::printfn("A char contains %d bytes.", @sizeof(c));
	io::printfn("A short contains %d bytes.", @sizeof(s));
	io::printfn("A long contains %d bytes.", @sizeof(l));
	io::printfn("A float contains %d bytes.", @sizeof(f));
	io::printfn("A double contains %d bytes.", @sizeof(d));
	io::printfn("A usz contains %d bytes.", @sizeof(u));
	io::printfn("An int[13] array occupies %d bytes.", @sizeof(arr));
}
