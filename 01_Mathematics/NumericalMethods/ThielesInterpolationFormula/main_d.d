// Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The 10 printed decimals are the stable ones: reciprocal differences magnify rounding, so later ones depend on the math library (D74).
// Like the original, it interpolates through 29 of the 32 table rows (the 2nd to the 30th).
import std.stdio, std.range, std.array, std.algorithm, std.math;

// Note (x64, ARM, RISC-V): real, which the Rosetta Code solution uses, has 64 mantissa bits on x64 Linux and macOS, 113 on ARM
// and RISC-V Linux and 53 on ARM macOS, which would change the later decimals by system, so double is used.
struct Domain {
    const double b, e, s;

    auto range() const pure /*nothrow*/ @safe /*@nogc*/ {
        return iota(b, e + s, s);
    }
}

double eval0(alias RY, alias X, alias Y)(in double x) pure nothrow @safe @nogc {
    double a = 0.0;
    foreach_reverse (immutable i; 2 .. X.length - 3)
        a = (x - X[i]) / (RY[i] - RY[i-2] + a);
    return Y[1] + (x - X[1]) / (RY[1] + a);
}

immutable struct Thiele {
    immutable double[] Y, X, rhoY, rhoX;

    this(double[] y, double[] x) immutable pure nothrow /*@safe*/
    in {
        assert(x.length > 2, "at least 3 values");
        assert(x.length == y.length, "input arrays not of same size");
    } do {
        this.Y = y.idup;
        this.X = x.idup;
        rhoY = rhoN(Y, X);
        rhoX = rhoN(X, Y);
    }

    this(in double function(double) pure nothrow @safe @nogc f,
         Domain d = Domain(0.0, 1.55, 0.05))
    immutable pure /*nothrow @safe*/ {
        auto xrng = d.range.array;
        this(xrng.map!f.array, xrng);
    }

    auto rhoN(immutable double[] y, immutable double[] x)
    pure nothrow @safe {
        immutable int N = cast(int) x.length;
        auto p = new double[][](N, N);
        p[0][] = y[];
        p[1][0 .. $ - 1] = (x[0 .. $-1] - x[1 .. $]) /
                           (p[0][0 .. $-1] - p[0][1 .. $]);
        foreach (immutable int j; 2 .. N - 1) {
            immutable M = N - j - 1;
            p[j][0..M] = p[j-2][1..M+1] + (x[0..M] - x[j..M+j]) /
                         (p[j-1][0 .. M] - p[j-1][1 .. M+1]);
        }
        return p.map!q{ a[1] }.array;
    }

    alias eval = eval0!(rhoY, X, Y);
    alias inverse = eval0!(rhoX, Y, X);
}

void main() {
    // Can't pass sin, cos and tan directly.
    immutable tsin = Thiele(x => x.sin);
    immutable tcos = Thiele(x => x.cos);
    immutable ttan = Thiele(x => x.tan);

    writefln("%.10f", tsin.inverse(0.5) * 6.0);
    writefln("%.10f", tcos.inverse(0.5) * 3.0);
    writefln("%.10f", ttan.inverse(1.0) * 4.0);
}
