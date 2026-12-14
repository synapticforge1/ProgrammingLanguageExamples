// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (a key array fixes the order, because D's associative arrays are unordered). See ATTRIBUTION.md.
import std.stdio: writeln, writefln;

void main() {
    // the associative array
    auto aa = ["hello":13, "world":31, "!":71];
    // D's associative arrays have no defined order, so the insertion order is kept apart
    string[] order = ["hello", "world", "!"];

    // how to iterate key/value pairs:
    foreach (key; order)
        writefln("key = %s, value = %s", key, aa[key]);

    // how to iterate the keys:
    foreach (key; order)
        writeln("key = ", key);

    // how to extract the keys, then check them against the array:
    foreach (key; order)
        if (key in aa)
            writeln("key = ", key);

    // how to iterate the values:
    foreach (key; order)
        writeln("value = ", aa[key]);
}
