// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Transliterated from main_py.py (the Rosetta Code Java solution uses a different method and prints a different result, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Float output follows D74: the bounding box and each area estimate are rounded to 14 significant digits (fmt).
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

public class Main {
    record Circle(double x, double y, double r) {}

    // 14 significant digits, an exact tie going to the even digit; Double.toString is the shortest form
    static String fmt(double x) {
        return Double.toString(new BigDecimal(x).round(new MathContext(14, RoundingMode.HALF_EVEN)).doubleValue());
    }

    // Van der Corput sequence, term n in the given base
    static double vdc(long n, int base) {
        double v = 0.0, denom = 1.0;
        while (n > 0) {
            denom *= base;
            long rem = n % base;
            n /= base;
            v += rem / denom;
        }
        return v;
    }

    static double[] boundingBox(List<Circle> cs) {
        double minx = Double.POSITIVE_INFINITY, maxx = Double.NEGATIVE_INFINITY;
        double miny = Double.POSITIVE_INFINITY, maxy = Double.NEGATIVE_INFINITY;
        for (Circle c : cs) {
            minx = Math.min(minx, c.x() - c.r());
            maxx = Math.max(maxx, c.x() + c.r());
            miny = Math.min(miny, c.y() - c.r());
            maxy = Math.max(maxy, c.y() + c.r());
        }
        return new double[] {minx, maxx, miny, maxy};
    }

    static boolean circleIsInCircle(Circle c1, Circle c2) {
        double dx = c2.x() - c1.x();
        double dy = c2.y() - c1.y();
        return dx * dx + dy * dy <= (c1.r() - c2.r()) * (c1.r() - c2.r());
    }

    static void removeCoveredCircles(List<Circle> cs) {
        for (int i = 0; i < cs.size(); i++)
            for (int j = cs.size() - 1; j > i; j--)
                if (circleIsInCircle(cs.get(i), cs.get(j)))
                    cs.remove(j);
    }

    public static void main(String[] args) {
        List<Circle> circles = new ArrayList<>(List.of(
            new Circle(1.6417233788, 1.6121789534, 0.0848270516),
            new Circle(-1.4944608174, 1.2077959613, 1.1039549836),
            new Circle(0.6110294452, -0.6907087527, 0.9089162485),
            new Circle(0.3844862411, 0.2923344616, 0.2375743054),
            new Circle(-0.2495892950, -0.3832854473, 1.0845181219),
            new Circle(1.7813504266, 1.6178237031, 0.8162655711),
            new Circle(-0.1985249206, -0.8343333301, 0.0538864941),
            new Circle(-1.7011985145, -0.1263820964, 0.4776976918),
            new Circle(-0.4319462812, 1.4104420482, 0.7886291537),
            new Circle(0.2178372997, -0.9499557344, 0.0357871187),
            new Circle(-0.6294854565, -1.3078893852, 0.7653357688),
            new Circle(1.7952608455, 0.6281269104, 0.2727652452),
            new Circle(1.4168575317, 1.0683357171, 1.1016025378),
            new Circle(1.4637371396, 0.9463877418, 1.1846214562),
            new Circle(-0.5263668798, 1.7315156631, 1.4428514068),
            new Circle(-1.2197352481, 0.9144146579, 1.0727263474),
            new Circle(-0.1389358881, 0.1092805780, 0.7350208828),
            new Circle(1.5293954595, 0.0030278255, 1.2472867347),
            new Circle(-0.5258728625, 1.3782633069, 1.3495508831),
            new Circle(-0.1403562064, 0.2437382535, 1.3804956588),
            new Circle(0.8055826339, -0.0482092025, 0.3327165165),
            new Circle(-0.6311979224, 0.7184578971, 0.2491045282),
            new Circle(1.4685857879, -0.8347049536, 1.3670667538),
            new Circle(-0.6855727502, 1.6465021616, 1.0593087096),
            new Circle(0.0152957411, 0.0638919221, 0.9771215985)
        ));
        circles.sort((a, b) -> Double.compare(b.r(), a.r()));

        System.out.println("Originally " + circles.size() + " circles");
        double[] bb = boundingBox(circles);
        System.out.println("Bounding box: (" + fmt(bb[0]) + ", " + fmt(bb[1]) + ", " + fmt(bb[2]) + ", " + fmt(bb[3]) + ")");
        removeCoveredCircles(circles);
        System.out.println("  down to " + circles.size() + "  due to some being wholly covered by others");

        bb = boundingBox(circles);
        double minx = bb[0], maxx = bb[1], miny = bb[2], maxy = bb[3];
        List<Circle> circles2 = new ArrayList<>();
        for (Circle c : circles) circles2.add(new Circle(c.x() - minx, c.y() - miny, c.r() * c.r()));
        double scalex = maxx - minx, scaley = maxy - miny;
        long pcount = 0, inside = 0;
        String last = "";

        while (true) {
            pcount++;
            double px = vdc(pcount - 1, 2) * scalex;
            double py = vdc(pcount - 1, 3) * scaley;
            for (Circle c : circles2) {
                double dx = px - c.x();
                double dy = py - c.y();
                if (dx * dx + dy * dy <= c.r()) {
                    inside++;
                    break;
                }
            }
            if (pcount % 100000 == 0) {
                double area = ((double) inside / (double) pcount) * scalex * scaley;
                System.out.println(String.format("Points: %8d, Area estimate: ", pcount) + fmt(area));
                String cur = String.format(Locale.ROOT, "%.4f", area);
                if (cur.equals(last)) break;
                last = cur;
            }
        }

        System.out.println("The value has settled to " + last);
    }
}
