// Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
// Transliterated from main_py.py (the Rosetta Code D solution is a divide-and-conquer search over random complex numbers, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
// state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y).
import std.math : sqrt;
import std.stdio : writefln;

struct XY {
    double x, y;
    long key;
}

double distance(const XY p1, const XY p2) {
    immutable dx = p2.x - p1.x, dy = p2.y - p1.y;
    return sqrt(dx * dx + dy * dy);
}

bool closestPair(XY[] input, out XY r1, out XY r2) {
    if (input.length < 2)
        throw new Exception("2 points required");
    XY[] s = input.dup;
    enum scale = 100.0;
    double dxi = 0.0;
    for (long j = 1;; j++) {
        immutable rp = cast(size_t)(j % s.length);
        immutable xi = s[rp];
        dxi = 2 * scale;
        foreach (p; 0 .. s.length) {
            if (p != rp) {
                immutable dq = distance(xi, s[p]);
                if (dq < dxi)
                    dxi = dq;
            }
        }
        immutable invB = 3 / dxi;
        immutable long mx = cast(long)(scale * invB) + 1;
        int[long] hm;
        foreach (ref p; s) {
            immutable long key = cast(long)(p.x * invB) * mx + cast(long)(p.y * invB);
            p.key = key;
            hm[key] = hm.get(key, 0) + 1;
        }
        XY[] s2;
        immutable long[9] nx = [-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1];
        foreach (p; s) {
            int nn = 0;
            foreach (ofs; nx) {
                nn += hm.get(p.key + ofs, 0);
                if (nn > 1) {
                    s2 ~= p;
                    break;
                }
            }
        }
        if (s2.length == 0)
            break;
        s = s2;
    }
    immutable invB2 = 1 / dxi;
    immutable long mx2 = cast(long)(scale * invB2) + 1;
    size_t[][long] hm2;
    foreach (i; 0 .. s.length) {
        immutable long key = cast(long)(s[i].x * invB2) * mx2 + cast(long)(s[i].y * invB2);
        s[i].key = key;
        hm2[key] ~= i;
    }
    double min = scale * 2;
    bool found = false;
    immutable long[9] nx2 = [-mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1];
    foreach (ip; 0 .. s.length) {
        immutable p = s[ip];
        foreach (ofs; nx2) {
            if (auto cell = (p.key + ofs) in hm2) {
                foreach (iq; *cell) {
                    if (ip != iq) {
                        immutable d1 = distance(p, s[iq]);
                        if (d1 < min) {
                            min = d1;
                            r1 = p;
                            r2 = s[iq];
                            found = true;
                        }
                    }
                }
            }
        }
    }
    return found;
}

long state = 1;

double coord() {
    state = state * 48271 % 2147483647;
    return cast(double)(state % 100000000) / 1e6;
}

void main() {
    enum n = 20000;
    XY[] points;
    foreach (i; 0 .. n) {
        immutable x = coord();
        immutable y = coord();
        points ~= XY(x, y, 0);
    }
    XY p1, p2;
    if (closestPair(points, p1, p2)) {
        writefln("Point 1: {X: %.6f, Y: %.6f}", p1.x, p1.y);
        writefln("Point 2: {X: %.6f, Y: %.6f}", p2.x, p2.y);
        writefln("Distance: %.10f", distance(p1, p2));
    }
}
