// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;
import std.algorithm: startsWith, endsWith;
import std.string: indexOf;
import std.conv: to;
import std.array: join;

string tf(bool b) { return b ? "True" : "False"; }

void main() {
    string s1 = "abracadabra";
    string s2 = "abra";
    writefln("%s begins with %s: %s", s1, s2, tf(s1.startsWith(s2)));
    writefln("%s ends with %s: %s", s1, s2, tf(s1.endsWith(s2)));
    long loc = s1.indexOf(s2);
    if (loc >= 0) {
        string[] indices;
        while (loc >= 0) {
            indices ~= loc.to!string;
            loc = s1.indexOf(s2, cast(size_t)(loc + 1));
        }
        writefln("%s contains %s at these indices: %s", s1, s2, indices.join(", "));
    } else {
        writefln("%s does not contain %s.", s1, s2);
    }
}
