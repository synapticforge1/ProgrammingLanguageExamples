// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module search_records;

import std::io;

struct Element
{
	String name;
	double population;
}

Element[10] list = {
	{ "Lagos", 21 },
	{ "Cairo", 15.2 },
	{ "Kinshasa-Brazzaville", 11.3 },
	{ "Greater Johannesburg", 7.55 },
	{ "Mogadishu", 5.85 },
	{ "Khartoum-Omdurman", 4.98 },
	{ "Dar Es Salaam", 4.7 },
	{ "Alexandria", 4.58 },
	{ "Abidjan", 4.4 },
	{ "Casablanca", 3.98 },
};

fn int find_name(String name)
{
	foreach (i, e : list) if (e.name == name) return (int)i;
	return -1;
}

fn int find_pop_below(double limit)
{
	foreach (i, e : list) if (e.population < limit) return (int)i;
	return -1;
}

fn int find_prefix(String prefix)
{
	foreach (i, e : list) if (e.name.len >= prefix.len && e.name[:prefix.len] == prefix) return (int)i;
	return -1;
}

fn void main()
{
	io::printfn("%d", find_name("Dar Es Salaam"));

	int i = find_pop_below(5);
	if (i < 0) { io::printn("*** not found ***"); }
	else { io::printn(list[i].name); }

	i = find_prefix("A");
	if (i < 0) { io::printn("*** not found ***"); }
	else { io::printfn("%g", list[i].population); }
}
