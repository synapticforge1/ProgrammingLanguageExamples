// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (meanStdDev and the histogram, which it imports from another task, are written out). See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: none in Phobos (std.random has uniform and discrete ones).
import std.stdio, std.math, std.range, std.algorithm;

struct Normals {
    double mu, sigma;
    double[2] state;
    size_t index = state.length;
    ulong seed = 1;
    enum empty = false;

    void popFront() pure nothrow { index++; }

    // the next uniform value, never 0
    double uniform01() pure nothrow {
        seed = seed * 48271 % 2147483647;
        return seed / 2147483647.0;
    }

    @property double front() {
        if (index >= state.length) {
            immutable double r = sqrt(-2 * uniform01.log) * sigma;
            immutable double x = 2 * PI * uniform01;
            state = [mu + r * x.cos, mu + r * x.sin];
            index = 0;
        }
        return state[index];
    }
}

double[2] meanStdDev(in double[] data) {
    double sx = 0.0, sxx = 0.0;
    foreach (x; data)
        sx += x;
    immutable mean = sx / data.length;
    foreach (x; data)
        sxx += (x - mean) ^^ 2;
    return [mean, sqrt(sxx / data.length)];
}

void showHistogram(in double[] data, in double lo, in double hi) {
    int[50] bins;
    immutable double width = (hi - lo) / bins.length;
    foreach (x; data)
        bins[min(cast(size_t) ((x - lo) / width), bins.length - 1)]++; // the largest value lies on the last edge
    writeln("Histogram data:");
    foreach (i, count; bins) {
        immutable double start = lo + i * width;
        writefln("Bin %d: [%.2f, %.2f] Count: %d", i + 1, start, start + width, count);
    }
}

void main() {
    const data = Normals(50.0, 4.0).take(100_000).array;
    immutable ms = data.meanStdDev;
    immutable lo = data.minElement, hi = data.maxElement;
    writefln("Sample mean = %.9f; Stddev = %.9f; max = %.9f; min = %.9f for %d values", ms[0], ms[1], hi, lo, data.length);
    data.showHistogram(lo, hi);
}
