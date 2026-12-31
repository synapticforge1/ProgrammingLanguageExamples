// Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
// Transliterated from main_py.py (the Rosetta Code Java solution is a divide-and-conquer search over random points, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
// state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y).
import java.io.PrintStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;

public class Main {
    static final class XY {
        final double x, y;
        long key;
        XY(double x, double y) { this.x = x; this.y = y; }
    }

    static double distance(XY p1, XY p2) {
        double dx = p2.x - p1.x, dy = p2.y - p1.y;
        return Math.sqrt(dx * dx + dy * dy);
    }

    static XY[] closestPair(List<XY> input) {
        if (input.size() < 2) throw new IllegalArgumentException("2 points required");
        List<XY> s = new ArrayList<>(input);
        final double scale = 100.0;
        double dxi = 0.0;
        for (long j = 1; ; j++) {
            int rp = (int) (j % s.size());
            XY xi = s.get(rp);
            dxi = 2 * scale;
            for (int p = 0; p < s.size(); p++) {
                if (p != rp) {
                    double dq = distance(xi, s.get(p));
                    if (dq < dxi) dxi = dq;
                }
            }
            double invB = 3 / dxi;
            long mx = (long) (scale * invB) + 1;
            HashMap<Long, Integer> hm = new HashMap<>();
            for (XY p : s) {
                long key = (long) (p.x * invB) * mx + (long) (p.y * invB);
                p.key = key;
                hm.merge(key, 1, Integer::sum);
            }
            List<XY> s2 = new ArrayList<>();
            long[] nx = {-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1};
            for (XY p : s) {
                int nn = 0;
                for (long ofs : nx) {
                    nn += hm.getOrDefault(p.key + ofs, 0);
                    if (nn > 1) {
                        s2.add(p);
                        break;
                    }
                }
            }
            if (s2.isEmpty()) break;
            s = s2;
        }
        double invB2 = 1 / dxi;
        long mx2 = (long) (scale * invB2) + 1;
        HashMap<Long, List<Integer>> hm2 = new HashMap<>();
        for (int i = 0; i < s.size(); i++) {
            XY p = s.get(i);
            long key = (long) (p.x * invB2) * mx2 + (long) (p.y * invB2);
            p.key = key;
            hm2.computeIfAbsent(key, k -> new ArrayList<>()).add(i);
        }
        double min = scale * 2;
        XY[] best = null;
        long[] nx2 = {-mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1};
        for (int ip = 0; ip < s.size(); ip++) {
            XY p = s.get(ip);
            for (long ofs : nx2) {
                List<Integer> cell = hm2.get(p.key + ofs);
                if (cell == null) continue;
                for (int iq : cell) {
                    if (ip != iq) {
                        double d1 = distance(p, s.get(iq));
                        if (d1 < min) {
                            min = d1;
                            best = new XY[] {p, s.get(iq)};
                        }
                    }
                }
            }
        }
        return best;
    }

    static long state = 1;

    static double coord() {
        state = state * 48271 % 2147483647;
        return (double) (state % 100000000) / 1e6;
    }

    public static void main(String[] args) {
        PrintStream out = new PrintStream(System.out, false, java.nio.charset.StandardCharsets.UTF_8);
        int n = 20000;
        List<XY> points = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            double x = coord();
            double y = coord();
            points.add(new XY(x, y));
        }
        XY[] r = closestPair(points);
        if (r != null) {
            out.println(String.format(Locale.ROOT, "Point 1: {X: %.6f, Y: %.6f}", r[0].x, r[0].y));
            out.println(String.format(Locale.ROOT, "Point 2: {X: %.6f, Y: %.6f}", r[1].x, r[1].y));
            out.println(String.format(Locale.ROOT, "Distance: %.10f", distance(r[0], r[1])));
        }
        out.flush();
    }
}
