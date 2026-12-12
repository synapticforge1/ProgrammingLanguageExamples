// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the folder's shared output and a local combinations function (the RC combinations3 module is not available). See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.range, std.array, std.conv;

alias iRNG = int[];

// k-element combinations of s, in lexicographic order
iRNG[] combinations(const iRNG s, size_t k) {
    if (k == 0)
        return [[]];
    iRNG[] res;
    foreach (i; 0 .. s.length)
        foreach (r; combinations(s[i + 1 .. $], k - 1))
            res ~= [s[i]] ~ r;
    return res;
}

iRNG[][] orderPart(iRNG blockSize...) {
    iRNG tot = iota(1, 1 + blockSize.sum).array;

    iRNG[][] p(iRNG s, in iRNG b) {
        if (b.empty)
            return [[]];
        iRNG[][] res;
        foreach (c; combinations(s, b[0]))
            foreach (r; p(setDifference(s, c).array, b.dropOne))
                res ~= c.dup ~ r;
        return res;
    }

    return p(tot, blockSize);
}

void main() {
    writeln("Tests of the partitions function:");
    foreach (b; [[2, 0, 2], [1, 1, 1]]) {
        writefln("\npartitions(%s) -> \n", b);
        foreach (part; orderPart(b))
            writefln("    %s", part);
    }
}
