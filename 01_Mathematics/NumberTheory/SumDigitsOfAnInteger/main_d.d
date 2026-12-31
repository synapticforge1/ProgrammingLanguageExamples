// Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.bigint, std.math : abs;

uint sumDigits(T)(T n, in uint base=10) pure nothrow
in (base > 1)
{
    typeof(return) total = 0;
    for ( ; n; n /= base)
        total += n % base;
    return total;
}

void main() {
    1.sumDigits.writeln;
    12_345.sumDigits.writeln;
    abs(-123_045).sumDigits.writeln;  // abs: the sign is dropped as main_py.py does
    sumDigits(0xfe, 16).writeln;
    sumDigits(0xf0e, 16).writeln;
}
