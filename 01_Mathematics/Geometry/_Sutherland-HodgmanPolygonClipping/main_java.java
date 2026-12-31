// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output: the Swing window is gone; it prints the vertices (each value rounded to 14 significant digits, D74) and writes plot.svg (D16). See ATTRIBUTION.md.
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.*;

public class Main {
    public static void main(String[] args) throws Exception {
        SutherlandHodgmanPanel panel = new SutherlandHodgmanPanel();
        System.out.println("Clipped polygon:");
        for (double[] p : panel.result)
            System.out.println("(" + fmt(p[0]) + ", " + fmt(p[1]) + ")");
        String svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"400\" viewBox=\"0 0 400 400\">\n"
            + "<rect width=\"400\" height=\"400\" fill=\"white\"/>\n"
            + "<path d=\"" + svgPath(panel.subject) + "\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>\n"
            + "<path d=\"" + svgPath(panel.clipper) + "\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n"
            + "<path d=\"" + svgPath(panel.result) + "\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>\n"
            + "</svg>\n";
        Files.write(Path.of("plot.svg"), svg.getBytes(StandardCharsets.UTF_8));
        System.out.println("Wrote plot.svg");
    }

    // 14 significant digits, an exact tie going to the even digit; Double.toString is the shortest form
    static String fmt(double x) {
        return Double.toString(new BigDecimal(x).round(new MathContext(14, RoundingMode.HALF_EVEN)).doubleValue());
    }

    // hundredths as an integer, so every language writes the same text: 116.67
    static String svgPath(List<double[]> pts) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < pts.size(); i++) {
            long x = (long) Math.floor(pts.get(i)[0] * 100 + 0.5), y = (long) Math.floor(pts.get(i)[1] * 100 + 0.5);
            sb.append(i == 0 ? "M " : "L ").append(String.format("%d.%02d %d.%02d ", x / 100, x % 100, y / 100, y % 100));
        }
        return sb.append("Z").toString();
    }
}

class SutherlandHodgmanPanel {
    List<double[]> subject, clipper, result;

    public SutherlandHodgmanPanel() {
        // these subject and clip points are assumed to be valid
        double[][] subjPoints = {{50, 150}, {200, 50}, {350, 150}, {350, 300},
        {250, 300}, {200, 250}, {150, 350}, {100, 250}, {100, 200}};

        double[][] clipPoints = {{100, 100}, {300, 100}, {300, 300}, {100, 300}};

        subject = new ArrayList<>(Arrays.asList(subjPoints));
        result  = new ArrayList<>(subject);
        clipper = new ArrayList<>(Arrays.asList(clipPoints));

        clipPolygon();
    }

    private void clipPolygon() {
        int len = clipper.size();
        for (int i = 0; i < len; i++) {

            int len2 = result.size();
            List<double[]> input = result;
            result = new ArrayList<>(len2);

            double[] A = clipper.get((i + len - 1) % len);
            double[] B = clipper.get(i);

            for (int j = 0; j < len2; j++) {

                double[] P = input.get((j + len2 - 1) % len2);
                double[] Q = input.get(j);

                if (isInside(A, B, Q)) {
                    if (!isInside(A, B, P))
                        result.add(intersection(A, B, P, Q));
                    result.add(Q);
                } else if (isInside(A, B, P))
                    result.add(intersection(A, B, P, Q));
            }
        }
    }

    private boolean isInside(double[] a, double[] b, double[] c) {
        return (a[0] - c[0]) * (b[1] - c[1]) > (a[1] - c[1]) * (b[0] - c[0]);
    }

    private double[] intersection(double[] a, double[] b, double[] p, double[] q) {
        double A1 = b[1] - a[1];
        double B1 = a[0] - b[0];
        double C1 = A1 * a[0] + B1 * a[1];

        double A2 = q[1] - p[1];
        double B2 = p[0] - q[0];
        double C2 = A2 * p[0] + B2 * p[1];

        double det = A1 * B2 - A2 * B1;
        double x = (B2 * C1 - B1 * C2) / det;
        double y = (A1 * C2 - A2 * C1) / det;

        return new double[]{x, y};
    }
}
