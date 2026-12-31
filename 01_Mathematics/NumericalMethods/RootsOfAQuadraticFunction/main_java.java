// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Numbers print rounded to 14 significant digits (D74), because the last digits depend on the form of the formula.
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;

public class Main {
    private static class Complex {
        double re, im;

        public Complex(double re, double im) {
            this.re = re;
            this.im = im;
        }

        @Override
        public boolean equals(Object obj) {
            if (obj == this) {return true;}
            if (!(obj instanceof Complex)) {return false;}
            Complex other = (Complex) obj;
            return (re == other.re) && (im == other.im);
        }

        @Override
        public String toString() {
            if (im == 0.0) {return num(re);}
            if (re == 0.0) {return num(im) + "i";}
            return num(re) + " + " + num(im) + "i";
        }
    }

    // 14 significant digits, an exact tie going to the even digit, written like Python's repr (1.0E9 becomes
    // 1000000000.0 and 1.0E-9 becomes 1e-09)
    private static String num(double x) {
        BigDecimal v = new BigDecimal(x).round(new MathContext(14, RoundingMode.HALF_EVEN));
        String s = Double.toString(v.doubleValue());
        if (!s.contains("E")) {return s;}
        if (Math.abs(x) >= 1.0) {
            s = v.stripTrailingZeros().toPlainString();
            return s.contains(".") ? s : s + ".0";
        }
        return s.replace(".0E", "E").replaceFirst("E-(\\d)$", "E-0$1").replace('E', 'e');
    }

    private static Complex[] quadraticRoots(double a, double b, double c) {
        Complex[] roots = new Complex[2];
        double d = b * b - 4.0 * a * c;  // discriminant
        double aa = a + a;

        if (d < 0.0) {
            double re = -b / aa;
            double im = Math.sqrt(-d) / aa;
            roots[0] = new Complex(re, im);
            roots[1] = new Complex(re, -im);
        } else if (b < 0.0) {
            // Avoid calculating -b - Math.sqrt(d), to avoid any
            // subtractive cancellation when it is near zero.
            double re = (-b + Math.sqrt(d)) / aa;
            roots[0] = new Complex(re, 0.0);
            roots[1] = new Complex(c / (a * re), 0.0);
        } else {
            // Avoid calculating -b + Math.sqrt(d).
            double re = (-b - Math.sqrt(d)) / aa;
            roots[0] = new Complex(re, 0.0);
            roots[1] = new Complex(c / (a * re), 0.0);
        }
        return roots;
    }

    public static void main(String[] args) {
        double[][] equations = {
            {1.0, 22.0, -1323.0},   // two distinct real roots
            {6.0, -23.0, 20.0},     //   with a != 1.0
            {1.0, -1.0e9, 1.0},     //   with one root near zero
            {1.0, 2.0, 1.0},        // one real root (double root)
            {1.0, 0.0, 1.0},        // two imaginary roots
            {1.0, 1.0, 1.0}         // two complex roots
        };
        for (int i = 0; i < equations.length; i++) {
            Complex[] roots = quadraticRoots(
                equations[i][0], equations[i][1], equations[i][2]);
            System.out.println("Equation(" + num(equations[i][0]) + ", "
                + num(equations[i][1]) + ", " + num(equations[i][2]) + ")");
            if (roots[0].equals(roots[1])) {
                System.out.println("X1,2 = " + roots[0]);
            } else {
                System.out.println("X1 = " + roots[0] + ", X2 = " + roots[1]);
            }
        }
    }
}
