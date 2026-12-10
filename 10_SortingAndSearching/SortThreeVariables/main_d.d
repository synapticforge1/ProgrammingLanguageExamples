// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the shared test data and output format and for current D (`do` replaces `body`). See ATTRIBUTION.md.
import std.stdio;

void main() {
    driver("lions, tigers, and", "bears, oh my!", "(from the \"Wizard of OZ\")");
    driver(77444, -12, 0);
}

void driver(T)(T x, T y, T z) {
    writeln("Before: x = ", x, "; y = ", y, "; z = ", z);
    sort3Var(x,y,z);
    writeln("After:  x = ", x, "; y = ", y, "; z = ", z);
}

void sort3Var(T)(ref T x, ref T y, ref T z)
out {
    assert(x<=y);
    assert(x<=z);
    assert(y<=z);
}
do {
    import std.algorithm : swap;

    if (x < y) {
        if (z < x) {
            swap(x,z);
        }
    } else if (y < z) {
        swap(x,y);
    } else {
        swap(x,z);
    }
    if (z<y) {
        swap(y,z);
    }
}
