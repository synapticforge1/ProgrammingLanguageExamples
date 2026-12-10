// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the shared test data and output format. See ATTRIBUTION.md.
import std.stdio, std.algorithm;

struct Pair { string name, value; }

void main() {
    Pair[] pairs = [{"David",  "Manager"},
                    {"Alice",  "Sales"},
                    {"Joanna", "Director"},
                    {"Henry",  "Admin"},
                    {"Tim",    "Sales"},
                    {"Juan",   "Admin"}];

    pairs.schwartzSort!q{ a.name };
    foreach (p; pairs)
        writefln("%-6s : %s", p.name, p.value);
}
