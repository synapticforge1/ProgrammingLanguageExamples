// Rosetta Code: Sort a list of object identifiers - https://rosettacode.org/wiki/Sort_a_list_of_object_identifiers
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.array : split;
import std.conv : to;
import std.algorithm : sort;

immutable string[] testCases = [
    "1.3.6.1.4.1.11.2.17.19.3.4.0.10",
    "1.3.6.1.4.1.11.2.17.5.2.0.79",
    "1.3.6.1.4.1.11.2.17.19.3.4.0.4",
    "1.3.6.1.4.1.11150.3.4.0.1",
    "1.3.6.1.4.1.11.2.17.19.3.4.0.1",
    "1.3.6.1.4.1.11150.3.4.0",
];

// a parsed representation
struct Oid {
    string text;
    ulong[] parts;
}

// "constructor" parses string representation
Oid newOid(string s) {
    Oid o;
    o.text = s;
    foreach (f; s.split(".")) {
        o.parts ~= f.to!ulong;
    }
    return o;
}

// lexicographic definition: less if prefix or if element is <
bool less(const Oid a, const Oid b) {
    foreach (x, v; b.parts) {
        if (x == a.parts.length || a.parts[x] < v) return true;
        if (a.parts[x] > v) break;
    }
    return false;
}

void main() {
    Oid[] oids;
    foreach (s; testCases) oids ~= newOid(s);
    oids.sort!less;
    foreach (o; oids) writeln(o.text);
}
