// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

struct Result {
    int sum;
    int difference;
}

fn Result addsub(int x, int y) {
    return { x + y, x - y };
}

fn void main() {
    Result r = addsub(33, 12);
    io::printfn("33 + 12 = %d", r.sum);
    io::printfn("33 - 12 = %d", r.difference);
}
