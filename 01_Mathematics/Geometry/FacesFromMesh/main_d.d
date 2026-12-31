// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Transliterated from main_ts.ts (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.algorithm;
import std.array;
import std.format;
import std.range;

alias Edge = int[2];

bool rotationEqual(const int[] a, const int[] b) {
    immutable n = a.length;
    foreach (r; 0 .. n) {
        bool ok = true;
        foreach (i; 0 .. n) {
            if (a[(r + i) % n] != b[i]) {
                ok = false;
                break;
            }
        }
        if (ok) return true;
    }
    return false;
}

// Checks if two perimeters are equal by rotation or reflection.
bool perimEqual(const int[] p1, const int[] p2) {
    if (p1.length != p2.length) return false;
    if (!p1.all!(x => p2.canFind(x)) || !p2.all!(x => p1.canFind(x))) return false;
    if (rotationEqual(p1, p2)) return true;
    return rotationEqual(p1, p2.retro.array);
}

Edge[] sortedEdges(const Edge[] e) {
    auto s = e.dup;
    s.sort!((x, y) => x[0] != y[0] ? x[0] < y[0] : x[1] < y[1]);
    return s;
}

// Converts a collection of edges into an ordered perimeter sequence; false when the format is invalid.
bool edgeToPeriphery(const Edge[] e, out int[] result) {
    auto edges = sortedEdges(e);
    if (edges.length == 0) return true;
    auto first = edges[0];
    edges = edges[1 .. $];
    int[] p = [first[0], first[1]];
    int last = first[1];
    while (edges.length > 0) {
        bool found = false;
        foreach (n, ed; edges) {
            immutable i = ed[0];
            immutable j = ed[1];
            if (i == last) {
                p ~= j;
                last = j;
            } else if (j == last) {
                p ~= i;
                last = i;
            } else {
                continue;
            }
            edges = edges[0 .. n] ~ edges[n + 1 .. $];
            found = true;
            break;
        }
        if (!found) return false;
    }
    result = p[0 .. $ - 1];
    return true;
}

void main() {
    writeln("Perimeter format equality checks:");
    writefln("  Q %s R", perimEqual([8, 1, 3], [1, 3, 8]) ? "==" : "!=");
    writefln("  U %s V", perimEqual([18, 8, 14, 10, 12, 17, 19], [8, 14, 10, 12, 17, 19, 18]) ? "==" : "!=");

    writeln("\nEdge to perimeter format translations:");
    immutable string[] names = ["E", "F", "G", "H"];
    immutable Edge[][] faces = [
        [[1, 11], [7, 11], [1, 7]],
        [[11, 23], [1, 17], [17, 23], [1, 11]],
        [[8, 14], [17, 19], [10, 12], [10, 14], [12, 17], [8, 18], [18, 19]],
        [[1, 3], [9, 11], [3, 11], [1, 11]],
    ];
    foreach (k, edges; faces) {
        int[] result;
        immutable ok = edgeToPeriphery(edges, result);
        writefln("  %s: {%s}", names[k], sortedEdges(edges).map!(x => format("(%d, %d)", x[0], x[1])).join(", "));
        if (ok) {
            writefln("     -> [%(%s, %)]", result);
        } else {
            writeln("     -> >>>Error! Invalid edge format<<<");
        }
    }
}
