// Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. toString and the printing follow main_py.py (whole numbers).
import std.stdio, std.conv, std.numeric, std.format;

struct V3 {
    union {
        immutable struct { double x, y, z; }
        immutable double[3] v;
    }

    double dot(in V3 rhs) const pure nothrow /*@safe*/ @nogc {
        return dotProduct(v, rhs.v);
    }

    V3 cross(in V3 rhs) const pure nothrow @safe @nogc {
        return V3(y * rhs.z - z * rhs.y,
                  z * rhs.x - x * rhs.z,
                  x * rhs.y - y * rhs.x);
    }

    string toString() const { return format("(%d, %d, %d)", cast(long)x, cast(long)y, cast(long)z); }
}

double scalarTriple(in V3 a, in V3 b, in V3 c) /*@safe*/ pure nothrow {
    return a.dot(b.cross(c));
}

V3 vectorTriple(in V3 a, in V3 b, in V3 c) @safe pure nothrow @nogc {
    return a.cross(b.cross(c));
}

void main() {
    immutable V3 a = {3, 4, 5},
                 b = {4, 3, 5},
                 c = {-5, -12, -13};

    writeln("a = ", a, ";  b = ", b, ";  c = ", c);
    writeln("a . b = ", cast(long)a.dot(b));
    writeln("a x b = ", a.cross(b));
    writeln("a . (b x c) = ", cast(long)scalarTriple(a, b, c));
    writeln("a x (b x c) = ", vectorTriple(a, b, c));
}
