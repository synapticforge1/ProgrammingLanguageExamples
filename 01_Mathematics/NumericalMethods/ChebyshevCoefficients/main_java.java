// Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The solution only computes the coefficients; chebyshevApprox and the table follow main_py.py.
// The last column checks |approx - func(x)| < 1e-12: the digits of the difference itself (up to 4.7e-13) depend on the rounding of the math library (D74).
import static java.lang.Math.*;
import java.util.Locale;
import java.util.function.Function;

public class Main {

    static double map(double x, double min_x, double max_x, double min_to,
            double max_to) {
        return (x - min_x) / (max_x - min_x) * (max_to - min_to) + min_to;
    }

    static void chebyshevCoef(Function<Double, Double> func, double min,
            double max, double[] coef) {

        int N = coef.length;

        for (int i = 0; i < N; i++) {

            double m = map(cos(PI * (i + 0.5f) / N), -1, 1, min, max);
            double f = func.apply(m) * 2 / N;

            for (int j = 0; j < N; j++) {
                coef[j] += f * cos(PI * j * (i + 0.5f) / N);
            }
        }
    }

    // f(x) = sum of c_k T_k(x) - c_0/2, with T_{k+1} = 2x T_k - T_{k-1}
    static double chebyshevApprox(double x, double min, double max, double[] coef) {
        double xMapped = map(x, min, max, -1, 1);
        double p0 = 1, p1 = xMapped;
        double res = coef[0] / 2 + coef[1] * p1;
        for (int i = 2; i < coef.length; i++) {
            double p2 = 2 * xMapped * p1 - p0;
            res += coef[i] * p2;
            p0 = p1;
            p1 = p2;
        }
        return res;
    }

    public static void main(String[] args) {
        final int N = 10;
        double[] c = new double[N];
        double min = 0, max = 1;
        chebyshevCoef(x -> cos(x), min, max, c);

        System.out.println("Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12");
        for (int i = 0; i <= 20; i++) {
            double x = map(i, 0, 20, min, max);
            double f = cos(x);
            double approx = chebyshevApprox(x, min, max, c);
            // Note (Java): String.format follows the system's language (0,500 on a German one), so Locale.ROOT fixes the decimal point.
            System.out.println(String.format(Locale.ROOT, "\t%.3f \t%.10f \t%.10f \t%s",
                    x, f, approx, abs(approx - f) < 1e-12 ? "yes" : "no"));
        }
    }
}
