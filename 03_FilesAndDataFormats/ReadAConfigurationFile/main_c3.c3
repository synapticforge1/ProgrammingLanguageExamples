// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module readconf;

import std::io;
import std::io::file;

// Parallel arrays keep insertion order, like the Python dict.
String[16] keys;
String[16] values;
int count;

fn void put(String key, String value)
{
	for (int i = 0; i < count; i++)
	{
		if (keys[i] == key)
		{
			values[i] = value;
			return;
		}
	}
	keys[count] = key;
	values[count] = value;
	count++;
}

fn int main(String[] args)
{
	char[]? data = file::load_temp("rsc/rosetta.conf");
	if (catch err = data)
	{
		io::printfn("Error: Configuration file not found: rsc/rosetta.conf");
		return 0;
	}
	put("Needs Peeling", "true");

	String text = (String)data;
	foreach (raw : text.tsplit("\n"))
	{
		String line = raw.trim();
		if (line.len == 0 || line[0] == '#' || line[0] == ';') continue;

		String key = line;
		String value = "";
		if (try space = line.index_of_char(' '))
		{
			key = line[:space];
			value = line[space + 1..];
		}
		switch (key)
		{
			case "FULLNAME": put("Full Name", value);
			case "FAVOURITEFRUIT": put("Favorite Fruit", value);
			case "NEEDSPEELING": put("Needs Peeling", value);
			case "SEEDSREMOVED": put("Seeds Removed", value);
			case "OTHERFAMILY":
				String list = "[";
				bool first = true;
				foreach (s : value.tsplit(","))
				{
					if (!first) list = list.tconcat(", ");
					first = false;
					list = list.tconcat("'").tconcat(s.trim()).tconcat("'");
				}
				put("Other Family", list.tconcat("]"));
			default:
				io::printfn("Encountered unexpected key %s=%s", key, value);
		}
	}

	for (int i = 0; i < count; i++)
	{
		io::printfn("%s:\n%s\n", keys[i], values[i]);
	}
	return 0;
}
