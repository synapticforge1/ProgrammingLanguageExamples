// Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// real2Rational is unchanged; the bound is 10 million so the exact fractions come out, and the result is reduced with gcd
// (the best denominator can be a multiple of the lowest one). The output is "n/d"; the decimal prints with %.7g.
import std.stdio, std.math, std.string, std.typecons, std.conv, std.numeric;

alias Fraction = Tuple!(int,"nominator", uint,"denominator");

Fraction real2Rational(in real r, in uint bound) /*pure*/ nothrow {
    if (r == 0.0) {
        return Fraction(0, 1);
    } else if (r < 0.0) {
        auto result = real2Rational(-r, bound);
        result.nominator = -result.nominator;
        return result;
    } else {
        uint best = 1;
        real bestError = real.max;

        foreach (i; 1 .. bound + 1) {
            // round is not pure.
            immutable real error = abs(i * r - round(i * r));
            if (error < bestError) {
                best = i;
                bestError = error;
            }
        }

        return Fraction(cast(int)round(best * r), best);
    }
}

void show(Fraction f) {
    immutable g = gcd(abs(f.nominator), f.denominator);
    writefln("%d/%d", f.nominator / cast(int)g, f.denominator / g);
}

void main() {
    immutable double[] floats = [0.9054054, 0.518518, 0.75];
    foreach (r; floats) {
        writef("%.7g ", r);
        show(real2Rational(r, 10_000_000));
    }
    foreach (s; "0.9054054 0.518518 0.75".split()) {
        writef("%s ", s);
        show(real2Rational(to!double(s), 10_000_000));
    }
}
