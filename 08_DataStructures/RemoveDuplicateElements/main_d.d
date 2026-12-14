// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.conv, std.array, std.algorithm;

// An element is either an integer or a string (the shared data mixes both).
struct Item {
    bool isStr;
    int n;
    string s;

    string show() const {
        return isStr ? "'" ~ s ~ "'" : n.to!string;
    }
}

Item num(int n) { return Item(false, n); }
Item str(string s) { return Item(true, 0, s); }

void main() {
    immutable data = [num(1), num(2), num(3), str("a"), str("b"), str("c"),
                      num(2), num(3), num(4), str("b"), str("c"), str("d")];

    // The hash only tells what was seen; the array keeps the first-occurrence order.
    bool[Item] hash;
    Item[] unique;
    foreach (el; data) {
        if (el !in hash) {
            hash[el] = true;
            unique ~= el;
        }
    }
    writeln("[", unique.map!(e => e.show).join(", "), "]");
}
