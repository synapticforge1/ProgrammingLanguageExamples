// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.array, std.algorithm, std.format;

string[] multiSplit(in string s, in string[] divisors) {
    string[] result;
    auto rest = s.idup;
    size_t offset = 0;

    while (true) {
        bool done = true;
        string delim;
        size_t delimIdx;
        {
            string best;
            foreach (j, const div; divisors) {
                const maybe = rest.find(div);
                if (maybe.length > best.length) {
                    best = maybe;
                    delim = div;
                    delimIdx = j;
                    done = false;
                }
            }
        }
        if (done) {
            if (rest.length > 0) result ~= "'" ~ rest.idup ~ "'";
            return result;
        } else {
            const t = rest.findSplit(delim);
            if (t[0].length > 0) result ~= "'" ~ t[0].idup ~ "'";
            result ~= format("(%d, %d)", delimIdx, offset + t[0].length);
            offset += t[0].length + delim.length;
            rest = t[2];
        }
    }
}

void main() {
    foreach (seps; [["==", "!=", "="], ["!=", "==", "="]])
        writeln("[", "a!===b=!=c".multiSplit(seps).join(", "), "]");
}
