// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

struct Triple { int gold, silver, bronze; }

void main() {
    // associative array literal, then more entries added by assignment
    auto olympicMedals = ["United States": Triple(1072, 859, 749),
                          "Soviet Union": Triple(473, 376, 355)];
    olympicMedals["Great Britain"] = Triple(246, 276, 284);
    olympicMedals["Germany"] = Triple(252, 260, 270);
    assert("Germany" in olympicMedals);

    // D associative arrays are unordered, so print in the insertion order
    foreach (country; ["United States", "Soviet Union", "Great Britain", "Germany"]) {
        auto t = olympicMedals[country];
        writefln("%s: Triple(gold=%d, silver=%d, bronze=%d)", country, t.gold, t.silver, t.bronze);
    }
}
