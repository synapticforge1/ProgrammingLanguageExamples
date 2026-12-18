// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module rosettacode;

import std::io, std::encoding::json, std::collections::object;

struct Sample
{
	int[2] blue;
	String ocean;
}

fn void main()
{
	// Serialize a new data structure (struct members are written in declaration order).
	Sample sample = { .blue = { 1, 2 }, .ocean = "water" };
	io::printn(json::marshal(tmem, sample));

	// Load a JSON string into an Object tree.
	Object* data = json::tparse(`{ "foo": 1, "bar": [10, "apples"] }`)!!;
	io::printfn("foo = %d", data.get_int("foo")!!);
	io::printfn("bar = %s", data.get("bar")!!);
}
