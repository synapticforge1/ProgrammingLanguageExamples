// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Only cautiQR (the method without cancellation) is kept. Changed from the Rosetta Code version: it divides by (2 * a),
// where "/ 2 * a" was wrong for a != 1, and gives -c / b for a == 0; it returns the non-real roots too, and the root computed first always comes first.
import std.complex;
import std.format : format;
import std.math : sqrt;
import std.stdio;
import std.string : indexOf;

Complex!double[] cautiQR(in double a, in double b, in double c)
pure nothrow {
    if (a == 0)
        return [complex(-c / b)]; // It's a linear function.
    immutable det = b ^^ 2 - 4 * a * c;
    if (det < 0) {
        immutable SD = sqrt(-det);
        return [complex(-b / (2 * a), SD / (2 * a)), complex(-b / (2 * a), -SD / (2 * a))];
    }
    immutable SD = sqrt(det);

    immutable x = (b * a < 0) ? (-b + SD) / (2 * a) : (-b - SD) / (2 * a);
    return [complex(x), complex(c / (a * x))];
}

// 14 significant digits (D74), plus ".0" on a whole number (Python's repr)
string num(double x) {
    auto s = format("%.14g", x);
    return (s.indexOf('.') < 0 && s.indexOf('e') < 0) ? s ~ ".0" : s;
}

string num(Complex!double z) {
    if (z.im == 0) return num(z.re);
    if (z.re == 0) return num(z.im) ~ "i";
    return num(z.re) ~ " + " ~ num(z.im) ~ "i";
}

void main() {
    immutable double[3][] equations = [
        [1.0, 22.0, -1323.0],   // two distinct real roots
        [6.0, -23.0, 20.0],     //   with a != 1.0
        [1.0, -1.0e9, 1.0],     //   with one root near zero
        [1.0, 2.0, 1.0],        // one real root (double root)
        [1.0, 0.0, 1.0],        // two imaginary roots
        [1.0, 1.0, 1.0]         // two complex roots
    ];
    foreach (e; equations) {
        immutable x = cautiQR(e[0], e[1], e[2]);
        writefln("Equation(%s, %s, %s)", num(e[0]), num(e[1]), num(e[2]));
        if (x[0] == x[1])
            writefln("X1,2 = %s", num(x[0]));
        else
            writefln("X1 = %s, X2 = %s", num(x[0]), num(x[1]));
    }
}
