// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py's table: normalization keeps the sign by subtracting a full turn instead of %, every unit is converted to the other three, each value rounded to 4 decimals). See ATTRIBUTION.md.
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.util.function.DoubleUnaryOperator;

public class Main {

    public static void main(String[] args) {
        PrintStream out = new PrintStream(System.out, false, StandardCharsets.UTF_8);
        double[] angles = {-2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 399, 6399, 1000000};
        String[] names = {"Degrees", "Gradians", "Mils", "Radians"};
        DoubleUnaryOperator[] normal = {Main::d2d, Main::g2g, Main::m2m, Main::r2r};
        DoubleUnaryOperator same = a -> a;
        DoubleUnaryOperator[][] convert = {
            {same, Main::d2g, Main::d2m, Main::d2r},
            {Main::g2d, same, Main::g2m, Main::g2r},
            {Main::m2d, Main::m2g, same, Main::m2r},
            {Main::r2d, Main::r2g, Main::r2m, same}};
        out.println(pad("Angle") + pad("Normalized") + pad("Unit") + pad("Degrees") + pad("Gradians") + pad("Mils") + "Radians");
        for (double angle : angles) {
            for (int i = 0; i < 4; i++) {
                double n = normal[i].applyAsDouble(angle);
                StringBuilder line = new StringBuilder(pad(fmt(angle)) + pad(fmt(n)) + pad(names[i]));
                for (int j = 0; j < 4; j++) {
                    String s = fmt(convert[i][j].applyAsDouble(n));
                    line.append(j < 3 ? pad(s) : s);
                }
                out.println(line);
            }
        }
        out.flush();
    }

    static String pad(String s) {
        return s + " ".repeat(Math.max(0, 16 - s.length()));
    }

    // Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
    // double, its exact error e comes from Dekker's two-product (no fma needed).
    static String fmt(double x) {
        double a = Math.abs(x), p = a * 10000.0;
        double c = 134217729.0 * a, ah = c - (c - a), al = a - ah;
        double e = (ah * 10000.0 - p) + al * 10000.0;
        double r = Math.floor(p), t = (p - r) - 0.5;
        long n = (long) r;
        if (t > 0 || (t == 0 && e > 0)) n++;
        else if (t == 0 && e == 0 && n % 2 == 1) n++;
        String frac = String.valueOf(10000 + n % 10000).substring(1);
        int len = 4;
        while (len > 1 && frac.charAt(len - 1) == '0') len--;
        return (x < 0 ? "-" : "") + (n / 10000) + "." + frac.substring(0, len);
    }

    private static final double DEGREE = 360D;
    private static final double GRADIAN = 400D;
    private static final double MIL = 6400D;
    private static final double RADIAN = (2 * Math.PI);

    private static double normalize(double a, double n) {
        while (a <= -n) a += n;
        while (a >= n) a -= n;
        return a;
    }

    private static double d2d(double a) {
        return normalize(a, DEGREE);
    }
    private static double d2g(double a) {
        return a * (GRADIAN / DEGREE);
    }
    private static double d2m(double a) {
        return a * (MIL / DEGREE);
    }
    private static double d2r(double a) {
        return a * (RADIAN / 360);
    }

    private static double g2d(double a) {
        return a * (DEGREE / GRADIAN);
    }
    private static double g2g(double a) {
        return normalize(a, GRADIAN);
    }
    private static double g2m(double a) {
        return a * (MIL / GRADIAN);
    }
    private static double g2r(double a) {
        return a * (RADIAN / GRADIAN);
    }

    private static double m2d(double a) {
        return a * (DEGREE / MIL);
    }
    private static double m2g(double a) {
        return a * (GRADIAN / MIL);
    }
    private static double m2m(double a) {
        return normalize(a, MIL);
    }
    private static double m2r(double a) {
        return a * (RADIAN / MIL);
    }

    private static double r2d(double a) {
        return a * (DEGREE / RADIAN);
    }
    private static double r2g(double a) {
        return a * (GRADIAN / RADIAN);
    }
    private static double r2m(double a) {
        return a * (MIL / RADIAN);
    }
    private static double r2r(double a) {
        return normalize(a, RADIAN);
    }
}
