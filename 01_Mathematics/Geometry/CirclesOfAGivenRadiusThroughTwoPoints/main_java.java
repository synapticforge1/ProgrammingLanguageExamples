// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output format (the lines of main_py.py; the error messages and the order of the checks follow main_py, the diameter case gives two equal circles; each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;
import java.util.Locale;
import java.util.Objects;

public class Main {
    // 14 significant digits, an exact tie going to the even digit; Double.toString is the shortest form
    static String fmt(double x) {
        return Double.toString(new BigDecimal(x).round(new MathContext(14, RoundingMode.HALF_EVEN)).doubleValue());
    }

    private static class Point {
        private final double x, y;

        public Point(Double x, Double y) {
            this.x = x;
            this.y = y;
        }

        public double distanceFrom(Point other) {
            double dx = x - other.x;
            double dy = y - other.y;
            return Math.sqrt(dx * dx + dy * dy);
        }

        @Override
        public boolean equals(Object other) {
            if (this == other) return true;
            if (other == null || getClass() != other.getClass()) return false;
            Point point = (Point) other;
            return x == point.x && y == point.y;
        }

        @Override
        public String toString() {
            return "Pt(x=" + fmt(x) + ", y=" + fmt(y) + ")";
        }
    }

    private static String circle(Point c, double r) {
        return "Circle(x=" + fmt(c.x) + ", y=" + fmt(c.y) + ", r=" + fmt(Math.abs(r)) + ")";
    }

    private static Point[] findCircles(Point p1, Point p2, double r) {
        if (r == 0.0) throw new IllegalArgumentException("radius of zero");
        if (Objects.equals(p1, p2)) throw new IllegalArgumentException("coincident points gives infinite number of Circles");
        double distance = p1.distanceFrom(p2);
        double diameter = 2.0 * r;
        if (distance > diameter) throw new IllegalArgumentException("separation of points > diameter");
        Point center = new Point((p1.x + p2.x) / 2.0, (p1.y + p2.y) / 2.0);
        if (distance == diameter) return new Point[]{center, center};
        double mirrorDistance = Math.sqrt(r * r - distance * distance / 4.0);
        double dx = (p2.x - p1.x) * mirrorDistance / distance;
        double dy = (p2.y - p1.y) * mirrorDistance / distance;
        return new Point[]{
            new Point(center.x - dy, center.y + dx),
            new Point(center.x + dy, center.y - dx)
        };
    }

    public static void main(String[] args) {
        System.setOut(new java.io.PrintStream(System.out, true, java.nio.charset.StandardCharsets.UTF_8));
        Point[] p = new Point[]{
            new Point(0.1234, 0.9876),
            new Point(0.8765, 0.2345),
            new Point(0.0000, 2.0000),
            new Point(0.0000, 0.0000)
        };
        Point[][] points = new Point[][]{
            {p[0], p[1]},
            {p[2], p[3]},
            {p[0], p[0]},
            {p[0], p[1]},
            {p[0], p[0]},
        };
        double[] radii = new double[]{2.0, 1.0, 2.0, 0.5, 0.0};
        for (int i = 0; i < radii.length; ++i) {
            Point p1 = points[i][0];
            Point p2 = points[i][1];
            double r = radii[i];
            System.out.print(String.format(Locale.ROOT, "Through points:\n  %s,\n  %s\n  and radius %f\nYou can construct the following circles:\n", p1, p2, r));
            try {
                Point[] circles = findCircles(p1, p2, r);
                System.out.print("  " + circle(circles[0], r) + "\n  " + circle(circles[1], r) + "\n\n");
            } catch (IllegalArgumentException ex) {
                System.out.print("  ERROR: " + ex.getMessage() + "\n\n");
            }
        }
    }
}
