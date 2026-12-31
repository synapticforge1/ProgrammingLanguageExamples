// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.format : format;

string bits(uint x) {
    return format("%032b", x);
}

void main() {
    int[] values = [0, 1, -1, 42, -42, 2147483647, int.min];
    foreach (n; values) {
        uint b = cast(uint) n;
        uint plusOne = ~b + 1;
        writefln("n=%d bits=%s flipped=%s plus_one=%s result=%d", n, bits(b), bits(~b), bits(plusOne), cast(int) plusOne);
    }
}
