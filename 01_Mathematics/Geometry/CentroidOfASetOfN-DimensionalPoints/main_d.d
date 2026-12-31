// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.array : appender;
import std.algorithm : map;
import std.conv : to;
import std.string : indexOf, join;

double[] centroid(const double[][] pts) {
    immutable n = pts.length;
    immutable d = pts[0].length;
    auto ctr = new double[d];
    ctr[] = 0.0;
    foreach (j; 0 .. d) {
        foreach (i; 0 .. n) {
            ctr[j] += pts[i][j];
        }
        ctr[j] /= n;
    }
    return ctr;
}

// to!string of a double is the shortest round-trip form; ".0" is added to a whole number, like Python's repr
string fmt(double x) {
    auto s = to!string(x);
    return s.indexOf('.') < 0 ? s ~ ".0" : s;
}

string braces(const double[] v) {
    string[] parts;
    foreach (x; v) parts ~= fmt(x);
    return "{" ~ parts.join(", ") ~ "}";
}

void main() {
    double[][][] sets = [
        [[1.0], [2.0], [3.0]],
        [[8.0, 2.0], [0.0, 0.0]],
        [[5.0, 5.0, 0.0], [10.0, 10.0, 0.0]],
        [[1.0, 3.1, 6.5], [-2.0, -5.0, 3.4], [-7.0, -4.0, 9.0], [2.0, 0.0, 3.0]],
        [[0.0, 0.0, 0.0, 0.0, 1.0], [0.0, 0.0, 0.0, 1.0, 0.0], [0.0, 0.0, 1.0, 0.0, 0.0], [0.0, 1.0, 0.0, 0.0, 0.0]],
    ];
    foreach (pts; sets) {
        string[] ps;
        foreach (p; pts) ps ~= braces(p);
        writeln("{", ps.join(", "), "} => Centroid: ", braces(centroid(pts)));
    }
}
