// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.file, std.string, std.range, std.algorithm, std.typecons, std.conv;

bool isIsogram(string s) {
    return s.array.sort.group.assocArray.values.uniq.walkLength == 1;
}

ulong isogramLevel(string s) {
    return s.count(s[0]);
}

// Formats words as a Python-style list: ['a', 'b']
string pyList(R)(R v) {
    return "[" ~ v.map!(w => "'" ~ w ~ "'").array.join(", ") ~ "]";
}

void main() {
    auto isograms = readText("rsc/unixdict.txt").splitLines.filter!(s => s.length > 0).filter!isIsogram.array;

    auto multi = isograms
        .filter!(s => isogramLevel(s) > 1).array
        .schwartzSort!(a => tuple(-cast(long)a.isogramLevel, -cast(long)a.length, a));

    // One line per n, from the largest n down
    while (!multi.empty) {
        immutable n = multi[0].isogramLevel;
        auto group = multi.filter!(s => isogramLevel(s) == n).array;
        writefln("(%d) %d-isograms: %s", group.length, n, pyList(group));
        multi = multi[group.length .. $];
    }

    auto hetero = isograms
        .filter!(s => isogramLevel(s) == 1 && s.length > 10).array
        .schwartzSort!(a => tuple(-cast(long)a.length, a));

    writeln;
    writefln("(%d) heterograms with more than 10 chars:", hetero.length);
    writeln(pyList(hetero));
}
