// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Transliterated from main_go.go (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.string;

struct Element {
    string name;
    double population;
}

immutable Element[] list = [
    {"Lagos", 21},
    {"Cairo", 15.2},
    {"Kinshasa-Brazzaville", 11.3},
    {"Greater Johannesburg", 7.55},
    {"Mogadishu", 5.85},
    {"Khartoum-Omdurman", 4.98},
    {"Dar Es Salaam", 4.7},
    {"Alexandria", 4.58},
    {"Abidjan", 4.4},
    {"Casablanca", 3.98},
];

long find(bool delegate(in Element) cond) {
    foreach (i, e; list)
        if (cond(e))
            return i;
    return -1;
}

void main() {
    writeln(find((in e) => e.name == "Dar Es Salaam"));

    auto i = find((in e) => e.population < 5);
    if (i < 0)
        writeln("*** not found ***");
    else
        writeln(list[i].name);

    i = find((in e) => e.name.startsWith("A"));
    if (i < 0)
        writeln("*** not found ***");
    else
        writeln(list[i].population);
}
