// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.string;

void main() {
    const s = "abcdefgh";
    enum n = 2, m = 3;

    writeln(s[n - 1 .. n - 1 + m]);

    writeln(s[n - 1 .. $]);

    writeln(s[0 .. $ - 1]);

    const i = s.indexOf("d");
    writeln(s[i .. i + m]);

    const j = s.indexOf("cd");
    writeln(s[j .. j + m]);
}
