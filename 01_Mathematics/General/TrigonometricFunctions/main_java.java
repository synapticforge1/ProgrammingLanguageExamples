// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Each value is printed rounded to 14 significant digits, a tie to the even digit (D74; String.format would round a tie up).
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;

public class Main {
        static String g14(double x) {
                return new BigDecimal(x).round(new MathContext(14, RoundingMode.HALF_EVEN)).stripTrailingZeros().toPlainString();
        }

        public static void main(String[] args) {
                //Pi / 4 is 45 degrees. All answers should be the same.
                double radians = Math.PI / 4;
                double degrees = 45.0;
                //sine
                System.out.println("Sine: " + g14(Math.sin(radians)) + " " + g14(Math.sin(Math.toRadians(degrees))));
                //cosine
                System.out.println("Cosine: " + g14(Math.cos(radians)) + " " + g14(Math.cos(Math.toRadians(degrees))));
                //tangent
                System.out.println("Tangent: " + g14(Math.tan(radians)) + " " + g14(Math.tan(Math.toRadians(degrees))));
                //arcsine
                double arcsin = Math.asin(Math.sin(radians));
                System.out.println("Arcsine: " + g14(arcsin) + " " + g14(Math.toDegrees(arcsin)));
                //arccosine
                double arccos = Math.acos(Math.cos(radians));
                System.out.println("Arccosine: " + g14(arccos) + " " + g14(Math.toDegrees(arccos)));
                //arctangent
                double arctan = Math.atan(Math.tan(radians));
                System.out.println("Arctangent: " + g14(arctan) + " " + g14(Math.toDegrees(arctan)));
        }
}
