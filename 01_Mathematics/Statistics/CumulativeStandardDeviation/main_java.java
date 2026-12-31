// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
// A stateful class that takes one number at a time.
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;

public class Main {
    int n = 0;
    double sum = 0;
    double sum2 = 0;

    public double sd(double x) {
	n++;
	sum += x;
	sum2 += x*x;

	return Math.sqrt(sum2/n - sum*sum/n/n);
    }

    // 14 significant digits (D74); Double.toString gives the shortest form, with ".0" on a whole number
    static String fmt(double x) {
        return Double.toString(new BigDecimal(x).round(new MathContext(14, RoundingMode.HALF_EVEN)).doubleValue());
    }

    public static void main(String[] args) {
        double[] testData = {2,4,4,4,5,5,7,9};
        Main sd = new Main();

        for (double x : testData) {
            System.out.println((int) x + ", " + fmt(sd.sd(x)));
        }
    }
}
