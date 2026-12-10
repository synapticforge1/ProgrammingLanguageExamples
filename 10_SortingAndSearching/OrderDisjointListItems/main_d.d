// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the shared test data and output format. See ATTRIBUTION.md.
import std.stdio, std.string, std.algorithm, std.array, std.range,
       std.conv;

T[] orderDisjointArrayItems(T)(in T[] data, in T[] items)
pure /*nothrow*/ @safe {
    int[] itemIndices;
    foreach (item; items.dup.sort().uniq) {
        immutable int itemCount = items.count(item).to!int;
        assert(data.count(item) >= itemCount,
               text("More of ", item, " than in data"));
        auto lastIndex = [-1];
        foreach (immutable _; 0 .. itemCount) {
            immutable start = lastIndex.back + 1;
            lastIndex ~= data[start .. $].countUntil(item).to!int + start;
        }
        itemIndices ~= lastIndex.dropOne;
    }

    itemIndices.sort();
    auto result = data.dup;
    foreach (index, item; zip(itemIndices, items))
        result[index] = item;
    return result;
}

// whitespace-separated words if the text has a space, else single characters
string[] toks(string s) {
    if (s.canFind(' '))
        return s.split;
    string[] r;
    foreach (c; s)
        r ~= c.to!string;
    return r;
}

void main() {
    immutable cases = [
        ["the cat sat on the mat", "mat cat"], ["the cat sat on the mat", "cat mat"],
        ["ABCABCABC", "CACA"], ["ABCABDABE", "EADA"], ["AB", "B"], ["AB", "BA"], ["ABBA", "BA"],
        ["", ""], ["A", "A"], ["AB", ""], ["ABBA", "AB"], ["ABAB", "AB"], ["ABAB", "BABA"],
        ["ABCCBA", "ACAC"], ["ABCCBA", "CACA"]];

    foreach (p; cases) {
        auto a = toks(p[0]);
        auto b = toks(p[1]);
        auto r = orderDisjointArrayItems(a, b);
        writefln("Data M: %-24s Order N: %-9s -> M' '%-(%s %)'",
                 "'" ~ a.join(" ") ~ "'", "'" ~ b.join(" ") ~ "'", r);
    }
}
