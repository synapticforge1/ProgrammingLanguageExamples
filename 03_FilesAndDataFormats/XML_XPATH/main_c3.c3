// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3's standard library has no XML parser, so a small hand-written tag search (plain elements and attributes
// only) stands in for the three XPath queries.
import std::io;
import std::io::file;

const usz NONE = 0xFFFFFFFF;

String doc;

// Position of `c` in doc at or after `from`, or NONE.
fn usz find_char(char c, usz from)
{
	for (usz i = from; i < doc.len; i++)
	{
		if (doc[i] == c) return i;
	}
	return NONE;
}

fn bool starts_at(usz at, String t)
{
	if (at + t.len > doc.len) return false;
	for (usz i = 0; i < t.len; i++)
	{
		if (doc[at + i] != t[i]) return false;
	}
	return true;
}

// The next "<tag" start tag at or after `from`; the name must end there (space, '>' or '/').
fn usz find_open(String tag, usz from)
{
	usz p = find_char('<', from);
	while (p != NONE)
	{
		usz e = p + 1 + tag.len;
		if (e < doc.len && starts_at(p + 1, tag))
		{
			char c = doc[e];
			if (c == ' ' || c == '>' || c == '/' || c == '\n' || c == '\t' || c == '\r') return p;
		}
		p = find_char('<', p + 1);
	}
	return NONE;
}

// The value of attribute `name` in the start tag at `open`.
fn String attribute(usz open, String name)
{
	usz end = find_char('>', open);
	for (usz i = open; i < end; i++)
	{
		if (doc[i] == ' ' && starts_at(i + 1, name) && starts_at(i + 1 + name.len, "=\""))
		{
			usz from = i + 1 + name.len + 2;
			return (String)doc[from:find_char('"', from) - from];
		}
	}
	return "";
}

// The text between the start tag at `open` and the next '<' (the text() of a leaf element).
fn String inner_text(usz open)
{
	usz from = find_char('>', open) + 1;
	return (String)doc[from:find_char('<', from) - from];
}

fn void main()
{
	doc = (String)file::load_temp("rsc/test3.xml")!!;

	// //item[1]: the first item
	usz item = find_open("item", 0);
	io::printfn("For the first item :  upc = %s and stock = %s", attribute(item, "upc"), attribute(item, "stock"));

	// //price/text()
	io::printf("\nThe prices of each item are : ");
	for (usz p = find_open("price", 0); p != NONE; p = find_open("price", p + 1))
	{
		io::printf("%s  ", inner_text(p));
	}
	io::printn();

	// //name
	io::printn("\nThe names of each item are as follows :");
	for (usz n = find_open("name", 0); n != NONE; n = find_open("name", n + 1))
	{
		io::printfn("  %s", inner_text(n));
	}
}
