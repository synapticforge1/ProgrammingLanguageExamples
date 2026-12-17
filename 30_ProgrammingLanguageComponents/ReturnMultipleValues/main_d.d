// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Uses its std.typecons tuple (without the mixin helper).
import std.stdio, std.typecons;

auto addSub(T)(T x, T y) {
    return tuple(x + y, x - y);
}

void main() {
    auto r = addSub(33, 12);
    auto a = r[0];
    auto b = r[1];

    writefln("33 + 12 = %d\n33 - 12 = %d", a, b);
}
