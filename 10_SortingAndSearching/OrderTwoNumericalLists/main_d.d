// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the shared test data and output. See ATTRIBUTION.md.
import std.stdio;
import std.string : format;

void main() {
    // D compares arrays lexicographically, as the RC solution's assert relies on.
    immutable lists = [
        [1, 2, 3, 4, 5],
        [1, 2, 1, 5, 2, 2],
        [1, 2, 1, 5, 2],
        [1, 2, 1, 5, 2],
        [1, 2, 1, 3, 2],
        [1, 2, 0, 4, 4, 0, 0, 0],
        [1, 2, 0, 4, 4, 1, 0, 0],
    ];
    foreach (i, l; lists) {
        string s;
        foreach (j, v; l) s ~= (j ? ", " : "") ~ format("%d", v);
        writefln("list%d : [%s]", i + 1, s);
    }
    writeln();
    foreach (i; 0 .. lists.length - 1)
        writefln("list%d > list%d = %s", i + 1, i + 2, lists[i] > lists[i + 1] ? "True" : "False");
}
