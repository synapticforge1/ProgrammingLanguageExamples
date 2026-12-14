// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.conv;
import std.stdio;
import std.string;

immutable CHARS = ["A","ö","Ж","€","𝄞"];
// D's standard library has no Unicode character names.
immutable NAMES = ["LATIN CAPITAL LETTER A", "LATIN SMALL LETTER O WITH DIAERESIS",
                   "CYRILLIC CAPITAL LETTER ZHE", "EURO SIGN", "MUSICAL SYMBOL G CLEF"];

void main() {
    writeln("Char  Name                                 Unicode  UTF-8         Decoded");
    foreach (i, c; CHARS) {
        auto bytes = cast(ubyte[]) c; //The raw bytes of a character can be accessed by casting
        auto unicode = cast(uint) to!dstring(c)[0]; //Convert from a UTF8 string to a UTF32 string, and cast the first character to a number
        string hex;
        foreach (j, b; bytes) hex ~= (j ? " " : "") ~ format("%02X", b);
        auto n = unicode <= 0xFFFF ? 4 : 5;
        auto m = unicode <= 0xFFFF ? 12 : 11;
        writefln("%s%*s  %-35s  U+%05X  %-*s  %s", c, n - 1, "", NAMES[i], unicode, m, hex, c);
    }
}
