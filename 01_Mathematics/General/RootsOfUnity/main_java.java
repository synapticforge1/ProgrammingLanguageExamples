// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output format (the list of main_py.py, each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;

public class Main {

    public static void main(String[] a) {
        for (int n = 1; n < 6; n++)
            unity(n);
    }

    // 14 significant digits, an exact tie going to the even digit; Double.toString is the shortest form
    static String fmt(double x) {
        return Double.toString(new BigDecimal(x).round(new MathContext(14, RoundingMode.HALF_EVEN)).doubleValue());
    }

    public static void unity(int n) {
        List<String> roots = new ArrayList<>();

        //all the way around the circle at even intervals
        for (double angle = 0; angle < 2 * Math.PI; angle += (2 * Math.PI) / n) {

            double real = Math.cos(angle); //real axis is the x axis

            if (Math.abs(real) < 1.0E-6)
                real = 0.0; //get rid of annoying sci notation

            double imag = Math.sin(angle); //imaginary axis is the y axis

            if (Math.abs(imag) < 1.0E-6)
                imag = 0.0;

            if (roots.isEmpty())
                roots.add("1");
            else if (imag == 0.0)
                roots.add(fmt(real));
            else if (real == 0.0)
                roots.add(fmt(imag) + "i");
            else
                roots.add(fmt(real) + " + " + fmt(imag) + "i");
        }
        System.out.println("[" + String.join(", ", roots) + "]");
    }
}
