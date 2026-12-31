// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
// A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
import std.stdio;

enum long M = 2147483647;
long state = 1;

long coordinate() @safe {
    state = state * 48271 % M;
    return 2 * state - M;
}

double pi(in uint nthrows) @safe {
    uint inside;
    foreach (immutable i; 0 .. nthrows) {
        immutable x = coordinate, y = coordinate;
        if (x * x + y * y < M * M)
            inside++;
    }
    return 4.0 * inside / nthrows;
}

void main() {
    foreach (immutable p; [3, 6, 7])
        writefln("%.7f", pi(10 ^^ p));
}
