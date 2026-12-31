// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and output format (the output of main_py.py, double instead of real, each value rounded to 14 significant digits with %.14g, D74). See ATTRIBUTION.md.
import std.stdio;
import std.math : atan, sin, cos, sqrt;
import std.string : indexOf;

void main() {
    auto v1 = VectorReal.fromSlope(1, 1);
    writeln("Pretty print:");
    writeln(v1);
    writeln();
    writeln("Addition:");
    auto v2 = v1 + v1;
    writeln(v2);
    writeln();
    writeln("Subtraction:");
    writeln(v2 - v1);
    writeln();
    writeln("Multiplication:");
    writeln(v1 * 2);
    writeln();
    writeln("Division:");
    writeln(v2 / 2);
}

alias VectorReal = Vector!double;

// %.14g, plus ".0" on a whole number (Python's repr)
string fmt(double x) {
    import std.format : format;
    auto s = format("%.14g", x);
    return (s.indexOf('.') < 0 && s.indexOf('e') < 0) ? s ~ ".0" : s;
}

struct Vector(T) {
    private T x, y;

    this(T x, T y) {
        this.x = x;
        this.y = y;
    }

    // the vector of the given slope and length, as main_py.py builds it
    static Vector fromSlope(T slope, T length) {
        T angle = atan(slope);
        return Vector(length * sin(angle), length * cos(angle));
    }

    auto opBinary(string op : "+")(Vector rhs) const {
        return Vector(x + rhs.x, y + rhs.y);
    }

    auto opBinary(string op : "-")(Vector rhs) const {
        return Vector(x - rhs.x, y - rhs.y);
    }

    auto opBinary(string op : "/")(T denom) const {
        return Vector(x / denom, y / denom);
    }

    auto opBinary(string op : "*")(T mult) const {
        return Vector(x * mult, y * mult);
    }

    void toString(scope void delegate(const(char)[]) sink) const {
        sink("Vector(slope=" ~ fmt(y / x) ~ ", length=" ~ fmt(sqrt(x * x + y * y)) ~ ")");
    }
}
