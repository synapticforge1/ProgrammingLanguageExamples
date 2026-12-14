// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::collections::map;

fn void main()
{
	// C3's HashMap is unordered, so the insertion order is kept apart
	HashMap{String, int} my_map;
	my_map.init(mem);
	defer my_map.free();
	my_map.set("hello", 13);
	my_map.set("world", 31);
	my_map.set("!", 71);
	String[3] order = { "hello", "world", "!" };

	// iterating over key-value pairs:
	foreach (key : order)
	{
		int value = my_map.get(key)!!;
		io::printfn("key = %s, value = %d", key, value);
	}

	// iterating over keys:
	foreach (key : order)
	{
		io::printfn("key = %s", key);
	}
	foreach (key : order)
	{
		io::printfn("key = %s", key);
	}

	// iterating over values:
	foreach (key : order)
	{
		io::printfn("value = %d", my_map.get(key)!!);
	}
}
