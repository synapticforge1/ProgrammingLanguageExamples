// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
import std.stdio, std.math, std.algorithm, std.array, std.traits;

enum long M = 2147483647;
long state = 1;

int dice5() @safe {
    state = state * 48271 % M;
    return cast(int)(state * 5 / M) + 1;
}

/**
Bin the answers to fn() and check bin counts are within
+/- delta % of repeats/bincount.
*/
void distCheck(TF)(TF func, in int nRepeats, in double delta) /*@safe*/
if (isCallable!TF) {
    int[int] counts;
    foreach (immutable i; 0 .. nRepeats)
        counts[func()]++;
    immutable int target = nRepeats / cast(int)counts.length;
    immutable int deltaCount = cast(int)(delta / 100.0 * target);

    writefln("Repetitions = %d, Expected = %d", nRepeats, target);
    writefln("Tolerance = %g%%, Max Error = %d\n", delta, deltaCount);
    writeln("Integer   Occurrences   Error  Acceptable");

    bool allAcceptable = true;
    foreach (immutable k; counts.keys.sort()) {
        immutable int error = abs(target - counts[k]);
        immutable bool acceptable = error <= deltaCount;
        if (!acceptable)
            allAcceptable = false;
        writefln("  %d        %5d      %5d     %s", k, counts[k], error, acceptable ? "Yes" : "No");
    }
    writefln("\nAcceptable overall: %s", allAcceptable ? "Yes" : "No");
}

void main() {
    distCheck(&dice5, 1_000_000, 0.5);
    writeln;
    distCheck(&dice5, 100_000, 0.5);
}
