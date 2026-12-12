// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.string, std.exception, std.file;

void main() {
    string[][immutable(ubyte)[]] an;
    immutable(ubyte)[][] order; // keys in first-seen order, so the output is deterministic
    foreach (w; "rsc/unixdict.txt".readText.splitLines) {
        if (w.length == 0) continue;
        auto k = w.dup.representation.sort().release.assumeUnique;
        if (k !in an) order ~= k;
        an[k] ~= w;
    }
    immutable m = an.byValue.map!q{ a.length }.reduce!max;
    foreach (k; order) {
        auto ws = an[k];
        if (ws.length == m)
            writeln("[", ws.map!(w => "'" ~ w ~ "'").join(", "), "]");
    }
}
