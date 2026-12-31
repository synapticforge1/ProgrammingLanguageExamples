// Rosetta Code: Determine if two triangles overlap - https://rosettacode.org/wiki/Determine_if_two_triangles_overlap
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and output format (the eight cases of main_py.py, each printed as "True True": result, then the expected result); the RC Det2D has a typo in its last term (P3.Item1 - P2.Item2), corrected here to P1.Item2 - P2.Item2. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;

namespace TriangleOverlap {
    class Triangle {
        public Tuple<double, double> P1 { get; set; }
        public Tuple<double, double> P2 { get; set; }
        public Tuple<double, double> P3 { get; set; }

        public Triangle(Tuple<double, double> p1, Tuple<double, double> p2, Tuple<double, double> p3) {
            P1 = p1;
            P2 = p2;
            P3 = p3;
        }

        public double Det2D() {
            return P1.Item1 * (P2.Item2 - P3.Item2)
                 + P2.Item1 * (P3.Item2 - P1.Item2)
                 + P3.Item1 * (P1.Item2 - P2.Item2);
        }

        public void CheckTriWinding(bool allowReversed) {
            var detTri = Det2D();
            if (detTri < 0.0) {
                if (allowReversed) {
                    var a = P3;
                    P3 = P2;
                    P2 = a;
                } else {
                    throw new Exception("Triangle has wrong winding direction");
                }
            }
        }

        public bool BoundaryCollideChk(double eps) {
            return Det2D() < eps;
        }

        public bool BoundaryDoesntCollideChk(double eps) {
            return Det2D() <= eps;
        }
    }

    class Program {
        static bool BoundaryCollideChk(Triangle t, double eps) {
            return t.BoundaryCollideChk(eps);
        }

        static bool BoundaryDoesntCollideChk(Triangle t, double eps) {
            return t.BoundaryDoesntCollideChk(eps);
        }

        static bool TriTri2D(Triangle t1, Triangle t2, double eps = 0.0, bool allowReversed = false, bool onBoundary = true) {
            // Triangles must be expressed anti-clockwise
            t1.CheckTriWinding(allowReversed);
            t2.CheckTriWinding(allowReversed);
            // 'onBoundary' determines whether points on boundary are considered as colliding or not
            var chkEdge = onBoundary
                ? (Func<Triangle, double, bool>)BoundaryCollideChk
                : BoundaryDoesntCollideChk;
            List<Tuple<double, double>> lp1 = new List<Tuple<double, double>>() { t1.P1, t1.P2, t1.P3 };
            List<Tuple<double, double>> lp2 = new List<Tuple<double, double>>() { t2.P1, t2.P2, t2.P3 };

            // for each edge E of t1
            for (int i = 0; i < 3; i++) {
                var j = (i + 1) % 3;
                // Check all points of t2 lay on the external side of edge E.
                // If they do, the triangles do not overlap.
                if (chkEdge(new Triangle(lp1[i], lp1[j], lp2[0]), eps) &&
                    chkEdge(new Triangle(lp1[i], lp1[j], lp2[1]), eps) &&
                    chkEdge(new Triangle(lp1[i], lp1[j], lp2[2]), eps)) {
                    return false;
                }
            }

            // for each edge E of t2
            for (int i = 0; i < 3; i++) {
                var j = (i + 1) % 3;
                // Check all points of t1 lay on the external side of edge E.
                // If they do, the triangles do not overlap.
                if (chkEdge(new Triangle(lp2[i], lp2[j], lp1[0]), eps) &&
                    chkEdge(new Triangle(lp2[i], lp2[j], lp1[1]), eps) &&
                    chkEdge(new Triangle(lp2[i], lp2[j], lp1[2]), eps)) {
                    return false;
                }
            }

            // The triangles overlap
            return true;
        }

        static void Show(bool got, bool expected) {
            Console.WriteLine("{0} {1}", got ? "True" : "False", expected ? "True" : "False");
        }

        static Tuple<double, double> P(double x, double y) {
            return new Tuple<double, double>(x, y);
        }

        static void Main(string[] args) {
            var t1 = new Triangle(P(0.0, 0.0), P(5.0, 0.0), P(0.0, 5.0));
            var t2 = new Triangle(P(0.0, 0.0), P(5.0, 0.0), P(0.0, 6.0));
            Show(TriTri2D(t1, t2), true);

            // need to allow reversed for this pair to avoid exception
            t1 = new Triangle(P(0.0, 0.0), P(0.0, 5.0), P(5.0, 0.0));
            t2 = new Triangle(P(0.0, 0.0), P(0.0, 6.0), P(5.0, 0.0));
            Show(TriTri2D(t1, t2, 0.0, true), true);

            t1 = new Triangle(P(0.0, 0.0), P(5.0, 0.0), P(0.0, 5.0));
            t2 = new Triangle(P(-10.0, 0.0), P(-5.0, 0.0), P(-1.0, 6.0));
            Show(TriTri2D(t1, t2), false);

            t1.P3 = P(2.5, 5.0);
            t2 = new Triangle(P(0.0, 4.0), P(2.5, -1.0), P(5.0, 4.0));
            Show(TriTri2D(t1, t2), true);

            t1 = new Triangle(P(0.0, 0.0), P(1.0, 1.0), P(0.0, 2.0));
            t2 = new Triangle(P(2.0, 1.0), P(3.0, 0.0), P(3.0, 2.0));
            Show(TriTri2D(t1, t2), false);

            t2 = new Triangle(P(2.0, 1.0), P(3.0, -2.0), P(3.0, 4.0));
            Show(TriTri2D(t1, t2), false);

            t1 = new Triangle(P(0.0, 0.0), P(1.0, 0.0), P(0.0, 1.0));
            t2 = new Triangle(P(1.0, 0.0), P(2.0, 0.0), P(1.0, 1.0));
            Show(TriTri2D(t1, t2), true);

            Show(TriTri2D(t1, t2, 0.0, false, false), false);
        }
    }
}
