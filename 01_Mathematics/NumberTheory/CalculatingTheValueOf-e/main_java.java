// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output format (the computed e and Math.E, each rounded to 14 significant digits, D74). See ATTRIBUTION.md.
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;

public class CalculateE {
    public static final double EPSILON = 1.0e-15;

    // 14 significant digits, an exact tie going to the even digit; Double.toString is the shortest form
    static String fmt(double x) {
        return Double.toString(new BigDecimal(x).round(new MathContext(14, RoundingMode.HALF_EVEN)).doubleValue());
    }

    public static void main(String[] args) {
        long fact = 1;
        double e = 2.0;
        int n = 2;
        double e0;
        do {
            e0 = e;
            fact *= n++;
            e += 1.0 / fact;
        } while (Math.abs(e - e0) >= EPSILON);
        System.out.println("Computed e = " + fmt(e));
        System.out.println("Real e = " + fmt(Math.E));
    }
}
