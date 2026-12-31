// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.complex;
import std.math;
import std.stdio;
import std.string : join;
import std.algorithm : map;
import std.array : array;

string py(bool b) {
    return b ? "True" : "False";
}

/// Test for floating point
bool isInteger(real v, real tol = 0.0) {
    return (v - floor(v)) <= tol || (ceil(v) - v) <= tol;
}

/// Test for complex numbers
bool isInteger(T)(Complex!T v, real tol = 0.0) {
    return isInteger(v.re, tol) && abs(v.im) <= tol;
}

void main() {
    auto list = [complex(1.0, 0.0), complex(2.0, 0.0), complex(3.0, 0.0),
                 complex(4.1, 0.0), complex(3.0, 4.0), complex(5.6, 0.0)];
    writeln("[", list.map!(c => py(isInteger(c))).join(", "), "]");

    writeln(py(isInteger(25.000000)));
    writeln(py(isInteger(24.999999)));
    writeln(py(isInteger(25.000100)));
    writeln(py(isInteger(-2.1e120)));
    writeln(py(isInteger(-5e-2)));
    writeln(py(isInteger(real.nan)));
    writeln(py(isInteger(real.infinity)));
    writeln(py(isInteger(complex(5.0, 0.0))));
    writeln(py(isInteger(complex(5.0, -5.0))));
}
