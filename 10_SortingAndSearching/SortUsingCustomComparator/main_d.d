// Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.string, std.algorithm, std.array;

void main() {
    auto parts = "Here are some sample strings to be sorted".split;
    parts.multiSort!(q{a.length > b.length}, q{a.toUpper < b.toUpper});
    writeln(parts.join(" "));
}
