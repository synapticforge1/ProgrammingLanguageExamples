// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

void main() {
    // It can be parametrized on the coordinate type:
    static struct Pair(T) {
        T x, y;
    }

    // A pair with floating point coordinates:
    auto p = Pair!double(1.0, 2.5);
    writefln("x=%.1f, y=%.1f", p.x, p.y);
}
