// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output (the table of main_py.py; BigDecimal gives the exact 11-decimal text). See ATTRIBUTION.md.
import java.io.PrintStream;
import java.math.BigDecimal;
import java.math.RoundingMode;

public class Main {
    public static double getDifference(double b1, double b2) {
        double r = (b2 - b1) % 360.0;
        if (r < -180.0)
            r += 360.0;
        if (r >= 180.0)
            r -= 360.0;
        return r;
    }

    static String fmt(double x) {
        String s = new BigDecimal(x).setScale(11, RoundingMode.HALF_EVEN).toPlainString();
        return " ".repeat(Math.max(0, 19 - s.length())) + s;
    }

    public static void main(String[] args) throws Exception {
        PrintStream out = new PrintStream(System.out, false, "UTF-8");
        double[][] data = {
            {20, 45}, {-45, 45}, {-85, 90}, {-95, 90}, {-45, 125}, {-45, 145},
            {29.4803, -88.6381}, {-78.3251, -159.036},
            {-70099.74233810938, 29840.67437876723},
            {-165313.6666297357, 33693.9894517456},
            {1174.8380510598456, -154146.66490124757},
            {60175.77306795546, 42213.07192354373}};
        out.println(".-------- b1 --------.-------- b2 --------.-------- db --------.");
        for (double[] d : data)
            out.println("| " + fmt(d[0]) + "| " + fmt(d[1]) + "| " + fmt(getDifference(d[0], d[1])) + "|");
        out.flush();
    }
}
