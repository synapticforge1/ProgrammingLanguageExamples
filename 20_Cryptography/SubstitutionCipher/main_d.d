// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (indexOf instead of std.string.tr, which treats '-' and '\' specially). See ATTRIBUTION.md.
import std.stdio;
import std.string;

enum PRINTABLE = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c";

// shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
string minstdShuffle(string s) {
    char[] chars = s.dup;
    ulong state = 1;
    for (size_t i = chars.length - 1; i > 0; i--) {
        state = state * 48271 % 2147483647;
        size_t j = cast(size_t)(state % (i + 1));
        char t = chars[i];
        chars[i] = chars[j];
        chars[j] = t;
    }
    return chars.idup;
}

void main() {
    string key = minstdShuffle(PRINTABLE);
    string text = "A simple example.";
    auto enc = encode(text, key);
    write("The original is: ", text, "\n");
    write("Encoding it with the key: ", key, "\n");
    write("Gives: ", enc, "\n");
    write("Decoding it by the same key gives: ", decode(enc, key), "\n");
}

string encode(string input, string key) {
    char[] result;
    foreach (c; input)
        result ~= key[PRINTABLE.indexOf(c)];
    return result.idup;
}

string decode(string input, string key) {
    char[] result;
    foreach (c; input)
        result ~= PRINTABLE[key.indexOf(c)];
    return result.idup;
}
