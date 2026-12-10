// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the shared test data and output format (ordered entries instead of an associative array). See ATTRIBUTION.md.
import std.algorithm;
import std.array;
import std.conv;
import std.stdio;
import std.format;

struct Entry {
    int score;
    string name;
}

void main() {
    // best-first, in the shared order (an associative array has no stable order)
    immutable Entry[] scores = [
        Entry(44, "Solomon"),
        Entry(42, "Jason"),
        Entry(42, "Errol"),
        Entry(41, "Garry"),
        Entry(41, "Bernard"),
        Entry(41, "Barry"),
        Entry(39, "Stephen")
    ];

    writeln;
    writeln("Scores to be ranked (best first):");
    foreach (e; scores) {
        writefln("        %d %s", e.score, e.name);
    }

    scores.standardRank;
    scores.modifiedRank;
    scores.denseRank;
    scores.ordinalRank;
    scores.fractionalRank;
}

int[] distinctDescending(const Entry[] data) {
    int[] values;
    foreach (e; data) values ~= e.score;
    return values.sort!"a>b".uniq.array;
}

void line(string rank, const Entry e) {
    writefln("  %3s, [%d, '%s']", rank, e.score, e.name);
}

// Standard ranking (1224)
void standardRank(const Entry[] data) {
    writeln;
    writeln("scRank:");

    int rank = 1;
    foreach (value; distinctDescending(data)) {
        int temp = rank;
        foreach (e; data) {
            if (e.score == value) {
                line(temp.to!string, e);
                rank++;
            }
        }
    }
}

// Modified ranking (1334)
void modifiedRank(const Entry[] data) {
    writeln;
    writeln("mcRank:");

    int rank = 0;
    foreach (value; distinctDescending(data)) {
        foreach (e; data) {
            if (e.score == value) {
                rank++;
            }
        }
        foreach (e; data) {
            if (e.score == value) {
                line(rank.to!string, e);
            }
        }
    }
}

// Dense ranking (1223)
void denseRank(const Entry[] data) {
    writeln;
    writeln("dRank:");

    int rank = 1;
    foreach (value; distinctDescending(data)) {
        foreach (e; data) {
            if (e.score == value) {
                line(rank.to!string, e);
            }
        }
        rank++;
    }
}

// Ordinal ranking (1234)
void ordinalRank(const Entry[] data) {
    writeln;
    writeln("oRank:");

    int rank = 1;
    foreach (value; distinctDescending(data)) {
        foreach (e; data) {
            if (e.score == value) {
                line(rank.to!string, e);
                rank++;
            }
        }
    }
}

// Fractional ranking (1, 2.5, 2.5, 5)
void fractionalRank(const Entry[] data) {
    writeln;
    writeln("fRank:");

    int rank = 0;
    foreach (value; distinctDescending(data)) {
        real avg = 0;
        int cnt;

        foreach (e; data) {
            if (e.score == value) {
                rank++;
                cnt++;
                avg += rank;
            }
        }
        avg /= cnt;

        foreach (e; data) {
            if (e.score == value) {
                line(format("%0.1f", avg), e);
            }
        }
    }
}
