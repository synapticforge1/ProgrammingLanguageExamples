// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Based on the Rosetta Code D solution (GFDL 1.3), reduced to its floating-point branch (an integer division by zero is a fatal exception on Windows, not an Error) and adapted to the shared output. See ATTRIBUTION.md.
import std.stdio, std.string, std.math, std.conv;

string divCheck(double numer, double denom) {
    double result = numer / denom;
    if (result.isInfinity || result.isNaN)
        return "Attempt to divide by zero";
    string s = to!string(result);
    return s.indexOf('.') >= 0 ? s : s ~ ".0";
}

void main() {
    writeln(divCheck(0, 40));
    writeln(divCheck(40, 0));
}
