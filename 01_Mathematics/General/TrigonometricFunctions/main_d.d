// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Each value is printed with "%.14g" (D74): 14 significant digits.
void main() {
    import std.stdio, std.math, std.format;

    enum degrees = 45.0L;
    enum t0 = degrees * PI / 180.0L;
    writefln("Sine: %s %s", format("%.14g", PI_4.sin), format("%.14g", t0.sin));
    writefln("Cosine: %s %s", format("%.14g", PI_4.cos), format("%.14g", t0.cos));
    writefln("Tangent: %s %s", format("%.14g", PI_4.tan), format("%.14g", t0.tan));

    immutable real t1 = PI_4.sin.asin;
    writefln("Arcsine: %s %s", format("%.14g", t1), format("%.14g", t1 * 180.0L / PI));

    immutable real t2 = PI_4.cos.acos;
    writefln("Arccosine: %s %s", format("%.14g", t2), format("%.14g", t2 * 180.0L / PI));

    immutable real t3 = PI_4.tan.atan;
    writefln("Arctangent: %s %s", format("%.14g", t3), format("%.14g", t3 * 180.0L / PI));
}
