// Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for LDC 1.43 (std.meta for std.typetuple, current alias syntax). See ATTRIBUTION.md.
// The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).
import std.meta, std.stdio, std.typecons;

template integrate(alias method) {
    template integrate(alias f) {
        double integrate(Float)(in Float a, in Float b,
                                in int steps) pure nothrow {
            Float s = 0.0;
            immutable Float h = (b - a) / steps;
            foreach (i; 0 .. steps)
                s += method!(f, Float)(a + h * i, h);
            return h * s;
        }
    }
}

double rectangularLeft(alias f, Float)(in Float x, in Float h)
pure nothrow {
    return f(x);
}

double rectangularMiddle(alias f, Float)(in Float x, in Float h)
pure nothrow {
    return f(x + h / 2);
}

double rectangularRight(alias f, Float)(in Float x, in Float h)
pure nothrow {
    return f(x + h);
}

double trapezium(alias f, Float)(in Float x, in Float h)
pure nothrow {
    return (f(x) + f(x + h)) / 2;
}

double simpson(alias f, Float)(in Float x, in Float h)
pure nothrow {
    return (f(x) + 4 * f(x + h / 2) + f(x + h)) / 6;
}

void main() {
    static double cube(in double x) pure nothrow { return x ^^ 3; }
    static double reciprocal(in double x) pure nothrow { return 1 / x; }
    static double identity(in double x) pure nothrow { return x; }
    alias funcs = AliasSeq!(cube, reciprocal, identity, identity);

    alias names = AliasSeq!("leftRect", "midRect", "rightRect", "trapezium", "simpson");

    alias ints = AliasSeq!(integrate!rectangularLeft,
                           integrate!rectangularMiddle,
                           integrate!rectangularRight,
                           integrate!trapezium,
                           integrate!simpson);

    immutable args = [tuple(0.0,     1.0,       100),
                      tuple(1.0,   100.0,     1_000),
                      tuple(0.0, 5_000.0, 5_000_000),
                      tuple(0.0, 6_000.0, 6_000_000)];

    foreach (i, f; funcs) {
        foreach (note; ["steps", "steps and fractions"]) {
            foreach (j, n; names) {
                alias integ = ints[j];
                writefln("%s integrated using %s", __traits(identifier, f), n);
                writefln("  from %.1f to %.1f (%d %s) = %.7f",
                         args[i][0], args[i][1], args[i][2], note, integ!f(args[i].expand));
            }
        }
    }
}
