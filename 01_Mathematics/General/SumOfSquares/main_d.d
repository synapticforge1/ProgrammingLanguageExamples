// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.traits, std.range;

T sumSquares(T)(T[] a) pure nothrow @safe @nogc {
    T sum = 0;
    foreach (e; a)
        sum += e ^^ 2;
    return sum;
}

auto sumSquares2(Range)(Range data) pure nothrow @safe @nogc {
    return reduce!q{a + b ^^ 2}(ForeachType!Range(0), data);
}

void main() {
    [1, 2, 3, 4, 5].sumSquares.writeln;
    [1, 2, 3, 4, 5].sumSquares2.writeln;
    iota(1, 6).sumSquares2.writeln;
    (int[]).init.sumSquares.writeln;
}
