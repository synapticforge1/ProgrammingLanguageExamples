// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
// A stateful struct that takes one number at a time.
// Note (x64, ARM, RISC-V): real has 64 mantissa bits on x64 Linux and macOS, 113 on ARM and RISC-V Linux, 53 on ARM macOS and in Windows MSVC builds; the 14 digits printed here are the same at each width.
import std.stdio, std.math, std.string;

struct StdDev {
    real sum = 0.0, sqSum = 0.0;
    long nvalues;

    void addNumber(in real input) pure nothrow {
        nvalues++;
        sum += input;
        sqSum += input ^^ 2;
    }

    real getStdDev() const pure nothrow {
        if (nvalues == 0)
            return 0.0;
        immutable real mean = sum / nvalues;
        return sqrt(sqSum / nvalues - mean ^^ 2);
    }
}

// 14 significant digits (D74), plus ".0" on a whole number, like Python's repr
string fmt(in real x) {
    auto s = format("%.14g", x);
    return (s.indexOf('.') < 0 && s.indexOf('e') < 0) ? s ~ ".0" : s;
}

void main() {
    StdDev stdev;

    foreach (el; [2.0, 4, 4, 4, 5, 5, 7, 9]) {
        stdev.addNumber(el);
        writefln("%g, %s", el, fmt(stdev.getStdDev()));
    }
}
