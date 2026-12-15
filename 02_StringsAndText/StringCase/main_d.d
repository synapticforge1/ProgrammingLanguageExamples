// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.string, std.algorithm, std.array, std.conv;
static import std.ascii;

string swapcase(string s) {
    return s.map!(c => std.ascii.isUpper(c) ? cast(char)std.ascii.toLower(c) : cast(char)std.ascii.toUpper(c)).array.to!string;
}

string capitalize(string s) {
    if (s.length == 0) return s;
    return s[0 .. 1].toUpper ~ s[1 .. $].toLower;
}

// like Python's str.title(): a letter after a non-letter starts a word
string title(string s) {
    string r;
    bool prevAlpha = false;
    foreach (c; s) {
        bool a = std.ascii.isAlpha(c);
        r ~= a ? (prevAlpha ? cast(char)std.ascii.toLower(c) : cast(char)std.ascii.toUpper(c)) : c;
        prevAlpha = a;
    }
    return r;
}

// like Python's string.capwords(): capitalize each space-separated word
string capwords(string s) {
    return s.split(" ").map!capitalize.join(" ");
}

void main() {
    immutable s = "alphaBETA";
    s.toUpper.writeln;
    s.toLower.writeln;
    s.swapcase.writeln;
    capitalize("fOo bAR").writeln;
    title("fOo bAR").writeln;
    capwords("fOo bAR").writeln;
    title("foo's bar").writeln;
    capwords("foo's bar").writeln;
}
