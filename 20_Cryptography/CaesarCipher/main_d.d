// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.traits;

S rot(S)(in S s, in int key) pure nothrow @trusted
if (isSomeString!S) {
    auto res = s.dup;

    foreach (immutable i, ref c; res) {
        if ('a' <= c && c <= 'z')
            c = cast(char)((c - 'a' + key) % 26 + 'a');
        else if ('A' <= c && c <= 'Z')
            c = cast(char)((c - 'A' + key) % 26 + 'A');
    }
    return cast(S)res;
}

void main() @safe {
    // The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
    writeln("HI".rot(2));
    writeln("HI".rot(20));

    enum key = 11;
    immutable txt = "The quick brown fox jumped over the lazy dogs";
    writeln(txt);
    writeln(txt.rot(key));
    writeln(txt.rot(key).rot(26 - key));
}
