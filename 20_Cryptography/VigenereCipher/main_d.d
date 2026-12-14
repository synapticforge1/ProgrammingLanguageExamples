// Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for current Phobos (removechars is gone) and the shared test data. See ATTRIBUTION.md.
import std.stdio, std.string, std.algorithm, std.array, std.conv;

// std.string.removechars is gone from current Phobos: keep only the letters A-Z with filter.
string onlyAZ(in string s) pure @safe {
    return s.filter!(c => c >= 'A' && c <= 'Z').array.to!string;
}

string encrypt(in string txt, in string key) pure @safe
in {
    assert(key.onlyAZ == key);
} do {
    string res;
    foreach (immutable i, immutable c; txt.toUpper.onlyAZ)
        res ~= cast(char)((c + key[i % $] - 2 * 'A') % 26 + 'A');
    return res;
}

string decrypt(in string txt, in string key) pure @safe
in {
    assert(key.onlyAZ == key);
} do {
    string res;
    foreach (immutable i, immutable c; txt.toUpper.onlyAZ)
       res ~= cast(char)((c - key[i % $] + 26) % 26 + 'A');
    return res;
}

void main() {
    immutable key = "VIGENERECIPHER";
    immutable original = "Beware the Jabberwock, my son!" ~
                         " The jaws that bite, the claws that catch!";
    immutable encoded = original.encrypt(key);
    writeln(original);
    writeln("Encrypted: ", encoded);
    writeln("Decrypted: ", encoded.decrypt(key));
}
