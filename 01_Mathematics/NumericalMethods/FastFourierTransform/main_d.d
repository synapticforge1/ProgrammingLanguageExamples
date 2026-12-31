// Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// This is the page's std.complex version; the output is the magnitude of each value, like main_py.py.
import std.stdio, std.algorithm, std.range, std.math, std.complex;

auto fft(T)(in T[] x) pure /*nothrow @safe*/ {
    immutable N = x.length;
    if (N <= 1) return x;
    const ev = x.stride(2).array.fft;
    const od = x[1 .. $].stride(2).array.fft;
    alias E = std.complex.expi;
    auto l = iota(N / 2).map!(k => ev[k] + T(E(-2* PI * k/N)) * od[k]);
    auto r = iota(N / 2).map!(k => ev[k] - T(E(-2* PI * k/N)) * od[k]);
    return l.chain(r).array;
}

void main() {
    writefln("%(%.3f %)", [1.0, 1, 1, 1, 0, 0, 0, 0].map!complex.array.fft.map!(c => std.complex.abs(c)));
}
