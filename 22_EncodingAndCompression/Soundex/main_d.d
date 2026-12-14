// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio : writefln;
import std.string : soundex, leftJustify;

void main() {
    immutable string[2][] pairs = [
        ["Ashcraft", "A261"], ["Ashcroft", "A261"], ["Gauss", "G200"], ["Ghosh", "G200"],
        ["Hilbert", "H416"], ["Heilbronn", "H416"], ["Lee", "L000"], ["Lloyd", "L300"],
        ["Moses", "M220"], ["Pfister", "P236"], ["Robert", "R163"], ["Rupert", "R163"],
        ["Rubin", "R150"], ["Tymczak", "T522"], ["Soundex", "S532"], ["Example", "E251"]];
    foreach (p; pairs)
        writefln("%s -> %s -> %s", p[0].leftJustify(9), p[1], soundex(p[0]) == p[1]);
}
