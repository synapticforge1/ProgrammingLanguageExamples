// Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.mathspecial;

// Note (x64, ARM, RISC-V): the precision of real differs by system, so only digits that are the same on all of them are printed.
real x2Dist(T)(in T[] data) pure nothrow @safe @nogc {
    immutable avg = data.sum / data.length;
    immutable sqs = reduce!((a, b) => a + (b - avg) ^^ 2)(0.0L, data);
    return sqs / avg;
}

real x2Prob(in real dof, in real distance) pure nothrow @safe @nogc {
    return gammaIncompleteCompl(dof / 2, distance / 2);
}

bool x2IsUniform(T)(in T[] data, in real significance=0.05L)
pure nothrow @safe @nogc {
    return x2Prob(data.length - 1.0L, x2Dist(data)) > significance;
}

void main() {
    immutable dataSets = [[199809, 200665, 199607, 200270, 199649],
                          [522573, 244456, 139979,  71531,  21461]];
    foreach (immutable ds; dataSets) {
        immutable dof = ds.length - 1;
        immutable dist = ds.x2Dist;
        immutable prob = x2Prob(dof, dist);
        writefln("Data set: %s", ds);
        writefln("dof: %d distance: %.4f", dof, dist);
        writefln("probability: %.4f", prob);
        writefln("uniform?  %s", ds.x2IsUniform ? "Yes" : "No");
    }
}
