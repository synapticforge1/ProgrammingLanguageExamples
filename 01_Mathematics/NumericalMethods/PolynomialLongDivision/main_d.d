// Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.range, std.algorithm, std.typecons, std.conv, std.format;

Tuple!(double[], double[]) polyDiv(in double[] inN, in double[] inD)
nothrow pure @safe {
    // Code smell: a function that does two things.
    static int trimAndDegree(T)(ref T[] poly) nothrow pure @safe @nogc {
        poly = poly.retro.find!q{ a != b }(0.0).retro;
        return cast(int)poly.length.signed - 1;
    }

    auto N = inN.dup;
    const(double)[] D = inD;
    const dD = trimAndDegree(D);
    auto dN = trimAndDegree(N);
    double[] q;
    if (dD < 0)
        throw new Error("ZeroDivisionError");
    if (dN >= dD) {
        q = [0.0].replicate(dN);
        while (dN >= dD) {
            auto d = [0.0].replicate(dN - dD) ~ D;
            immutable mult = q[dN - dD] = N[$ - 1] / d[$ - 1];
            d[] *= mult;
            N[] -= d[];
            dN = trimAndDegree(N);
        }
    } else
        q = [0.0];
    return tuple(q, N);
}

// the results as a list, with ".0" on a whole number
string show(in double[] poly) {
    return "[" ~ poly.map!(x => format(x == cast(long) x ? "%.1f" : "%.14g", x)).join(", ") ~ "]";
}

void main() {
    immutable N = [-42.0, 0.0, -12.0, 1.0];
    immutable D = [-3.0, 1.0, 0.0, 0.0];
    writeln("POLYNOMIAL LONG DIVISION");
    writefln("  %s / %s =", N, D);
    const result = polyDiv(N, D);
    writefln(" %s remainder %s", show(result[0]), show(result[1]));
}
