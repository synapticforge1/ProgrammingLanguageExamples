// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (the regex commatize, which needs a compile-time regex and the removed 'body' keyword, is a short loop; the last column starts three spaces after the power). See ATTRIBUTION.md.
import std.bigint;
import std.conv;
import std.exception;
import std.stdio;

string commatize(BigInt v) {
    string s = v.to!string;
    string o;
    foreach (i, c; s) {
        if (i > 0 && (s.length - i) % 3 == 0) {
            o ~= ',';
        }
        o ~= c;
    }
    return o;
}

BigInt sqrt(BigInt x) {
    enforce(x >= 0);

    auto q = BigInt(1);
    while (q <= x) {
        q <<= 2;
    }
    auto z = x;
    auto r = BigInt(0);
    while (q > 1) {
        q >>= 2;
        auto t = z;
        t -= r;
        t -= q;
        r >>= 1;
        if (t >= 0) {
            z = t;
            r += q;
        }
    }
    return r;
}

void main() {
    writeln("The integer square root of integers from 0 to 65 are:");
    foreach (i; 0..66) {
        write(sqrt(BigInt(i)), ' ');
    }
    writeln;

    writeln("\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:");
    writeln("power                                    7 ^ power                                                 integer square root");
    writeln("----- --------------------------------------------------------------------------------- -----------------------------------------");
    auto pow7 = BigInt(7);
    immutable bi49 = BigInt(49);
    for (int i = 1; i <= 73; i += 2) {
        writefln("%2d %84s   %41s", i, pow7.commatize, sqrt(pow7).commatize);
        pow7 *= bi49;
    }
}
