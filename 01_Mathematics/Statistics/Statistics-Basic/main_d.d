// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data; the naive method is added. See ATTRIBUTION.md.
// Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
// Note (x64, ARM, RISC-V): real has 64 mantissa bits on x64 Linux and macOS, 113 on ARM and RISC-V Linux, 53 on ARM macOS and in Windows MSVC builds; the 6 decimals printed here are the same at each width.
import std.stdio, std.algorithm, std.array, std.typecons,
       std.range, std.exception;

double uniform01() @safe {
    static ulong state = 1;
    state = state * 48271 % 2147483647;
    return state / 2147483647.0;
}

auto stdDevMeanNaive(R)(R numbers) @safe {
    if (numbers.empty)
        return tuple(0.0L, 0.0L);

    real mean = numbers.sum(0.0L) / numbers.length;
    real var = numbers.map!(x => (x - mean) ^^ 2).sum(0.0L) / numbers.length;
    return tuple(var ^^ 0.5L, mean);
}

auto stdDevMean(R)(R numbers) /*nothrow*/ @safe /*@nogc*/ {
    if (numbers.empty)
        return tuple(0.0L, 0.0L);

    real sx = 0.0, sxx = 0.0;
    ulong n;
    foreach (x; numbers) {
        sx += x;
        sxx += real(x) ^^ 2;
        n++;
    }
    return tuple((n * sxx - sx ^^ 2) ^^ 0.5L / n, sx / n);
}

void showHistogram01(R)(R numbers) /*@safe*/ {
    enum maxWidth = 50; // N. characters.
    ulong[10] bins;
    foreach (immutable x; numbers) {
        immutable index = cast(size_t)(x * bins.length);
        enforce(index >= 0 && index < bins.length);
        bins[index]++;
    }
    immutable maxFreq = bins[].reduce!max;

    foreach (immutable n, immutable i; bins)
        writefln("%3.1f: %s", n / real(bins.length),
                 replicate("+", cast(size_t)(i * maxWidth / maxFreq)));
    writeln;
}

void main() {
    foreach (immutable p; 1 .. 6) {
        // stored, because a lazy range would draw new numbers on each pass
        auto n = iota(10L ^^ p).map!(_ => uniform01()).array;
        writefln("\n##\n## %d numbers\n##", 10L ^^ p);
        writefln("  Naive  method: sd: %8.6f, mean: %8.6f", n.stdDevMeanNaive.expand);
        writefln("  Second method: sd: %8.6f, mean: %8.6f", n.stdDevMean.expand);
        writeln;
        n.showHistogram01;
    }
}
