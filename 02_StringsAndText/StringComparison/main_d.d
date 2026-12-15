// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

string show(T)(T v) {
    import std.conv : to;
    static if (is(T == string)) return "'" ~ v ~ "'";
    else return v.to!string;
}

void compare(T)(T a, T b) {
    writeln();
    if (a < b) writeln(show(a), " is strictly less than ", show(b));
    if (a <= b) writeln(show(a), " is less than or equal to ", show(b));
    if (a > b) writeln(show(a), " is strictly greater than ", show(b));
    if (a >= b) writeln(show(a), " is greater than or equal to ", show(b));
    if (a == b) writeln(show(a), " is equal to ", show(b));
    if (a != b) writeln(show(a), " is not equal to ", show(b));
}

void main() {
    compare("YUP", "YUP");
    compare("BALL", "BELL");
    compare("24", "123");
    compare(24, 123);
    compare(5, 5);
}
